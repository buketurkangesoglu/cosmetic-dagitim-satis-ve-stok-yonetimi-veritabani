USE SatisStok;
GO
SET XACT_ABORT ON;
BEGIN TRAN;

--Sipariş verisi varsa tekrar çalıştırmayı engeller
IF EXISTS (SELECT 1 FROM dbo.Siparisler)
    THROW 50001, N'Siparisler zaten dolu. Bu blok yalnizca bos veritabaninda calistirilmalidir.', 1;

-- 1) SİPARİŞLER (260 adet, son ~14 aya yayılmış)
;WITH n AS (
    SELECT TOP (260) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS i
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
),
m AS (SELECT Musteri_ID, IndirimOrani, ROW_NUMBER() OVER (ORDER BY Musteri_ID) AS rn, COUNT(*) OVER () AS adet FROM dbo.Musteriler),
d AS (SELECT Depo_ID,    ROW_NUMBER() OVER (ORDER BY Depo_ID)    AS rn, COUNT(*) OVER () AS adet FROM dbo.Depolar),
c AS (SELECT Calisan_ID, ROW_NUMBER() OVER (ORDER BY Calisan_ID) AS rn, COUNT(*) OVER () AS adet FROM dbo.Calisanlar)
INSERT INTO dbo.Siparisler (Musteri_ID, Adres_ID, Depo_ID, Calisan_ID, Siparis_Tarihi, Durum, Indirim_Orani)
SELECT m.Musteri_ID, a.Adres_ID, d.Depo_ID, c.Calisan_ID,
       DATEADD(MINUTE, (n.i * 37) % 1440,
               CAST(DATEADD(DAY, -(10 + (n.i * 53) % 410), CAST(SYSDATETIME() AS DATE)) AS DATETIME2(0))),
       CASE WHEN n.i % 10 = 0 THEN 'Iptal'
            WHEN n.i % 10 = 1 THEN 'Beklemede'
            WHEN n.i % 10 IN (2,3) THEN 'Onaylandi'
            ELSE 'Tamamlandi' END,
       m.IndirimOrani
FROM n
JOIN m ON m.rn = (n.i * 7) % m.adet + 1
JOIN d ON d.rn = n.i % d.adet + 1
JOIN c ON c.rn = (n.i * 5) % c.adet + 1
JOIN dbo.MusteriAdresleri a ON a.Musteri_ID = m.Musteri_ID AND a.VarsayilanMi = 1
ORDER BY n.i;

-- Yardımcı geçici tablolar
SELECT s.Siparis_ID, s.Depo_ID, s.Indirim_Orani, s.Durum, s.Siparis_Tarihi,
       ROW_NUMBER() OVER (ORDER BY s.Siparis_ID) AS i
INTO #sip FROM dbo.Siparisler s;

SELECT Urun_ID, Birim_Fiyat, ROW_NUMBER() OVER (ORDER BY Urun_ID) AS rn, COUNT(*) OVER () AS adet
INTO #urn FROM dbo.Urunler;

-- 2) SİPARİŞ DETAYLARI (her siparişte 1-4 farklı ürün)
;WITH k AS (SELECT 1 AS k UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4)
INSERT INTO dbo.SiparisDetaylari (Siparis_ID, Urun_ID, Miktar, Birim_Fiyat, Indirim_Orani)
SELECT s.Siparis_ID, u.Urun_ID, 1 + (s.i * k.k) % 5, u.Birim_Fiyat, s.Indirim_Orani
FROM #sip s
JOIN k ON k.k <= 1 + (s.i % 4)
JOIN #urn u ON u.rn = (s.i * 3 + k.k * 7) % u.adet + 1;

-- Sipariş toplamları
UPDATE o SET Toplam_Tutar = t.Toplam
FROM dbo.Siparisler o
JOIN (SELECT Siparis_ID, SUM(Satir_Tutari) AS Toplam FROM dbo.SiparisDetaylari GROUP BY Siparis_ID) t
  ON t.Siparis_ID = o.Siparis_ID;

-- 3) ÖDEMELER (iptal ve beklemedeki siparişlere ödeme yok)
INSERT INTO dbo.Odemeler (Siparis_ID, Tutar, Odeme_Yontemi, Durum, Odeme_Tarihi)
SELECT s.Siparis_ID, o.Toplam_Tutar,
       CHOOSE(s.i % 4 + 1, 'Nakit', 'KrediKarti', 'Havale', 'Cek'),
       CASE WHEN s.Durum = 'Tamamlandi' AND s.i % 13 <> 0 THEN 'Tamamlandi'
            WHEN s.Durum = 'Onaylandi'  AND s.i % 2 = 0  THEN 'Tamamlandi'
            ELSE 'Bekliyor' END,
       DATEADD(HOUR, 2, s.Siparis_Tarihi)
FROM #sip s
JOIN dbo.Siparisler o ON o.Siparis_ID = s.Siparis_ID
WHERE s.Durum IN ('Tamamlandi', 'Onaylandi');

-- 4) KARGOLAR
INSERT INTO dbo.Kargolar (Siparis_ID, Kargo_Firmasi, Takip_No, Durum, Kargoya_Verilis_Tarihi, Teslim_Tarihi)
SELECT s.Siparis_ID,
       CHOOSE(s.i % 3 + 1, N'Yurtiçi Kargo', N'Aras Kargo', N'DHL Express'),
       'TRK' + RIGHT('00000000' + CAST(s.Siparis_ID AS VARCHAR(10)), 8),
       d.Durum,
       CASE WHEN d.Durum = 'Hazirlaniyor' THEN NULL ELSE DATEADD(DAY, 1, s.Siparis_Tarihi) END,
       CASE WHEN d.Durum = 'TeslimEdildi' THEN DATEADD(DAY, 3 + s.i % 3, s.Siparis_Tarihi) ELSE NULL END
FROM #sip s
CROSS APPLY (SELECT CASE WHEN s.Durum = 'Tamamlandi' AND s.i % 11 <> 0 THEN 'TeslimEdildi'
                         WHEN s.Durum = 'Tamamlandi' THEN 'Kargoda'
                         WHEN s.i % 2 = 0 THEN 'Kargoda'
                         ELSE 'Hazirlaniyor' END AS Durum) d
WHERE s.Durum IN ('Tamamlandi', 'Onaylandi');

-- 5) STOK ÇIKIŞI (iptal siparişler hariç): hareket + stok düşümü
INSERT INTO dbo.StokHareketleri (Depo_ID, Urun_ID, Hareket_Tipi, Miktar, Siparis_ID, Aciklama, Hareket_Tarihi)
SELECT s.Depo_ID, d.Urun_ID, 'Cikis', d.Miktar, s.Siparis_ID, N'Satış çıkışı', s.Siparis_Tarihi
FROM #sip s
JOIN dbo.SiparisDetaylari d ON d.Siparis_ID = s.Siparis_ID
WHERE s.Durum <> 'Iptal';

UPDATE st SET Miktar = st.Miktar - x.Toplam, Guncelleme_Tarihi = SYSDATETIME()
FROM dbo.Stoklar st
JOIN (SELECT s.Depo_ID, d.Urun_ID, SUM(d.Miktar) AS Toplam
      FROM #sip s JOIN dbo.SiparisDetaylari d ON d.Siparis_ID = s.Siparis_ID
      WHERE s.Durum <> 'Iptal'
      GROUP BY s.Depo_ID, d.Urun_ID) x
  ON x.Depo_ID = st.Depo_ID AND x.Urun_ID = st.Urun_ID;

-- 6) İADELER (teslim edilmiş siparişlerin bazı satırlarından 1'er adet)
INSERT INTO dbo.Iadeler (Detay_ID, Depo_ID, Miktar, Neden, Iade_Tarihi)
SELECT d.Detay_ID, s.Depo_ID, 1,
       CHOOSE(d.Detay_ID % 3 + 1, N'Ürün hasarlı geldi', N'Beğenilmedi', N'Yanlış ürün gönderildi'),
       DATEADD(DAY, 6, s.Siparis_Tarihi)
FROM #sip s
JOIN dbo.SiparisDetaylari d ON d.Siparis_ID = s.Siparis_ID
WHERE s.Durum = 'Tamamlandi' AND s.i % 11 <> 0 AND d.Detay_ID % 9 = 0;

-- İade stok girişi (trigger henüz yok, bu yüzden elle yapıyoruz)
INSERT INTO dbo.StokHareketleri (Depo_ID, Urun_ID, Hareket_Tipi, Miktar, Iade_ID, Aciklama, Hareket_Tarihi)
SELECT i.Depo_ID, d.Urun_ID, 'Giris', i.Miktar, i.Iade_ID, N'Müşteri iadesi', i.Iade_Tarihi
FROM dbo.Iadeler i JOIN dbo.SiparisDetaylari d ON d.Detay_ID = i.Detay_ID;

UPDATE st SET Miktar = st.Miktar + x.Toplam, Guncelleme_Tarihi = SYSDATETIME()
FROM dbo.Stoklar st
JOIN (SELECT i.Depo_ID, d.Urun_ID, SUM(i.Miktar) AS Toplam
      FROM dbo.Iadeler i JOIN dbo.SiparisDetaylari d ON d.Detay_ID = i.Detay_ID
      GROUP BY i.Depo_ID, d.Urun_ID) x
  ON x.Depo_ID = st.Depo_ID AND x.Urun_ID = st.Urun_ID;

-- 7) FİYAT GEÇMİŞİ (her ürüne 2 değişiklik; zincir güncel fiyatta biter)
INSERT INTO dbo.FiyatGecmisi (Urun_ID, Eski_Fiyat, Yeni_Fiyat, Degisim_Tarihi)
SELECT Urun_ID, CAST(Birim_Fiyat * 0.90 AS DECIMAL(18,2)), CAST(Birim_Fiyat * 0.95 AS DECIMAL(18,2)),
       DATEADD(DAY, -300, SYSDATETIME())
FROM dbo.Urunler
UNION ALL
SELECT Urun_ID, CAST(Birim_Fiyat * 0.95 AS DECIMAL(18,2)), Birim_Fiyat,
       DATEADD(DAY, -120, SYSDATETIME())
FROM dbo.Urunler;

DROP TABLE #sip;
DROP TABLE #urn;
COMMIT;
GO