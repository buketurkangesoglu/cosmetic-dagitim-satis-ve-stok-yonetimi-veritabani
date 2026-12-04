USE SatisStok;
GO

;WITH
-- 1) Alt kategorileri recursive CTE ile ana kategoriye bağla
KatAgac AS (
    SELECT Kategori_ID, Kategori_ID AS Ana_ID, Kategori_Adi AS Ana_Adi
    FROM dbo.Kategoriler
    WHERE Ust_Kategori_ID IS NULL
    UNION ALL
    SELECT k.Kategori_ID, a.Ana_ID, a.Ana_Adi
    FROM dbo.Kategoriler k
    JOIN KatAgac a ON k.Ust_Kategori_ID = a.Kategori_ID
),
-- 2) Son 12 ay (içinde bulunulan ay dahil) başlangıcı
Donem AS (
    SELECT DATEADD(MONTH, -11, DATEFROMPARTS(YEAR(SYSDATETIME()), MONTH(SYSDATETIME()), 1)) AS Baslangic
),
-- 3) Satır bazında düz veri (iptaller hariç); iade tutarı satıra bağlanır
Satir AS (
    SELECT s.Siparis_ID, s.Musteri_ID,
           DATEFROMPARTS(YEAR(s.Siparis_Tarihi), MONTH(s.Siparis_Tarihi), 1) AS Ay,
           ad.Sehir_ID, ka.Ana_ID, ka.Ana_Adi,
           sd.Urun_ID, sd.Miktar, sd.Satir_Tutari,
           CAST(ISNULL(ia.Iade_Miktar, 0) * sd.Birim_Fiyat * (1 - sd.İndirim_Orani / 100.0) AS DECIMAL(18,2)) AS Iade_Tutari
    FROM dbo.Siparisler s
    JOIN Donem dn                 ON s.Siparis_Tarihi >= dn.Baslangic
    JOIN dbo.SiparisDetaylari sd  ON sd.Siparis_ID = s.Siparis_ID
    JOIN dbo.Urunler u            ON u.Urun_ID = sd.Urun_ID
    JOIN KatAgac ka               ON ka.Kategori_ID = u.Kategori_ID
    JOIN dbo.MusteriAdresleri ad  ON ad.Adres_ID = s.Adres_ID
    LEFT JOIN (SELECT Detay_ID, SUM(Miktar) AS Iade_Miktar
               FROM dbo.Iadeler GROUP BY Detay_ID) ia ON ia.Detay_ID = sd.Detay_ID
    WHERE s.Durum <> 'Iptal'
),
-- 4) Sipariş bazında: ödeme tamamlanmamış mı, kargoya verilmemiş mi
SiparisDurum AS (
    SELECT s.Siparis_ID,
           CASE WHEN EXISTS (SELECT 1 FROM dbo.Odemeler o
                             WHERE o.Siparis_ID = s.Siparis_ID AND o.Durum = 'Tamamlandi')
                THEN 0 ELSE 1 END AS OdemeEksik,
           CASE WHEN EXISTS (SELECT 1 FROM dbo.Kargolar k
                             WHERE k.Siparis_ID = s.Siparis_ID AND k.Durum IN ('Kargoya Verildi','Teslim Edildi'))
                THEN 0 ELSE 1 END AS KargoEksik
    FROM dbo.Siparisler s
),
-- 5) Ana kategori x şehir x ay özeti
Aylik AS (
    SELECT l.Ana_ID, l.Ana_Adi, l.Sehir_ID, l.Ay,
           SUM(l.Satir_Tutari)                      AS Brut_Ciro,
           SUM(l.Satir_Tutari - l.Iade_Tutari)      AS Net_Ciro,
           COUNT(DISTINCT l.Musteri_ID)             AS Tekil_Musteri,
           COUNT(DISTINCT l.Siparis_ID)             AS Siparis_Adedi,
           COUNT(DISTINCT CASE WHEN d.OdemeEksik = 1 THEN l.Siparis_ID END) AS Odemesi_Tamamlanmamis,
           COUNT(DISTINCT CASE WHEN d.KargoEksik = 1 THEN l.Siparis_ID END) AS Kargoya_Verilmemis
    FROM Satir l
    JOIN SiparisDurum d ON d.Siparis_ID = l.Siparis_ID
    GROUP BY l.Ana_ID, l.Ana_Adi, l.Sehir_ID, l.Ay
),
-- 6) Her ana kategoride en çok satan ürün (adet bazlı)
UrunSatis AS (
    SELECT Ana_ID, Urun_ID, SUM(Miktar) AS Adet,
           ROW_NUMBER() OVER (PARTITION BY Ana_ID ORDER BY SUM(Miktar) DESC, Urun_ID) AS Sira
    FROM Satir
    GROUP BY Ana_ID, Urun_ID
)
SELECT a.Ay,
       a.Ana_Adi                      AS Ana_Kategori,
       sh.Sehir_Adi                   AS Sehir,
       a.Brut_Ciro,
       a.Net_Ciro,
       a.Tekil_Musteri,
       CAST(a.Brut_Ciro / NULLIF(a.Siparis_Adedi, 0) AS DECIMAL(18,2)) AS Ortalama_Sepet,
       CAST(CASE WHEN DATEDIFF(MONTH, LAG(a.Ay) OVER (PARTITION BY a.Ana_ID, a.Sehir_ID ORDER BY a.Ay), a.Ay) = 1
                 THEN (a.Net_Ciro - LAG(a.Net_Ciro) OVER (PARTITION BY a.Ana_ID, a.Sehir_ID ORDER BY a.Ay)) * 100.0
                      / NULLIF(LAG(a.Net_Ciro) OVER (PARTITION BY a.Ana_ID, a.Sehir_ID ORDER BY a.Ay), 0)
            END AS DECIMAL(9,2))      AS Net_Ciro_Degisim_Yuzde,
       a.Odemesi_Tamamlanmamis,
       a.Kargoya_Verilmemis,
       u.Urun_Adi                     AS Kategorinin_En_Cok_Satani
FROM Aylik a
JOIN dbo.Sehirler sh     ON sh.Sehir_ID = a.Sehir_ID
JOIN UrunSatis us        ON us.Ana_ID = a.Ana_ID AND us.Sira = 1
JOIN dbo.Urunler u       ON u.Urun_ID = us.Urun_ID
ORDER BY a.Ana_Adi, sh.Sehir_Adi, a.Ay;
GO