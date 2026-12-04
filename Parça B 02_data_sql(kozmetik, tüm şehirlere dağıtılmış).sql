USE SatisStok;
GO

-her 4. müşteri Kurumsal %10, her 7. müşteri %5 indirimli)
;WITH n AS (
    SELECT TOP (80) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS i
    FROM sys.all_objects
)
INSERT INTO dbo.Musteriler (Ad, Soyad, FirmaAdi, Email, Telefon, MusteriTipi, IndirimOrani)
SELECT
    CHOOSE((i-1)%10+1, N'Ahmet',N'Fatma',N'Mehmet',N'Ayşe',N'Mustafa',N'Emine',N'Ali',N'Hatice',N'Hüseyin',N'Zeynep'),
    CHOOSE((i*3)%10+1, N'Yılmaz',N'Kaya',N'Demir',N'Şahin',N'Çelik',N'Yıldız',N'Öztürk',N'Aydın',N'Arslan',N'Doğan'),
    CASE WHEN i % 4 = 0 THEN N'Güzellik Merkezi ' + CAST(i AS NVARCHAR(10)) ELSE NULL END,
    'musteri' + CAST(i AS VARCHAR(10)) + '@example.com',
    '0532' + RIGHT('0000000' + CAST(i * 7919 AS VARCHAR(10)), 7),
    CASE WHEN i % 4 = 0 THEN 'Kurumsal' ELSE 'Bireysel' END,
    CASE WHEN i % 4 = 0 THEN 10 WHEN i % 7 = 0 THEN 5 ELSE 0 END
FROM n;

-- Varsayılan adres: müşteriler TÜM şehirlere dağıtılır
;WITH sh AS (
    SELECT Sehir_ID, ROW_NUMBER() OVER (ORDER BY Sehir_ID) AS rn, COUNT(*) OVER () AS adet
    FROM dbo.Sehirler
)
INSERT INTO dbo.MusteriAdresleri (Musteri_ID, Sehir_ID, Adres_Baslik, Adres_Satiri, PostaKodu, VarsayilanMi)
SELECT m.Musteri_ID, sh.Sehir_ID, N'Ev',
       N'Örnek Mah. ' + CAST(m.Musteri_ID AS NVARCHAR(10)) + N'. Sok. No:' + CAST(m.Musteri_ID % 40 + 1 AS NVARCHAR(10)),
       '34000', 1
FROM dbo.Musteriler m
JOIN sh ON sh.rn = (m.Musteri_ID % sh.adet) + 1;

-- Her 3. müşteriye ikinci adres (farklı şehir)
;WITH sh AS (
    SELECT Sehir_ID, ROW_NUMBER() OVER (ORDER BY Sehir_ID) AS rn, COUNT(*) OVER () AS adet
    FROM dbo.Sehirler
)
INSERT INTO dbo.MusteriAdresleri (Musteri_ID, Sehir_ID, Adres_Baslik, Adres_Satiri, PostaKodu, VarsayilanMi)
SELECT m.Musteri_ID, sh.Sehir_ID, N'İş',
       N'Ticaret Cad. No:' + CAST(m.Musteri_ID AS NVARCHAR(10)), '06000', 0
FROM dbo.Musteriler m
JOIN sh ON sh.rn = ((m.Musteri_ID + 17) % sh.adet) + 1
WHERE m.Musteri_ID % 3 = 0;

-- Ürünler (32 adet, fiyatlar TRY cinsinden örnek)
INSERT INTO dbo.Urunler (Kategori_ID, Marka_ID, Urun_Adi, SKU, Birim_Fiyat)
SELECT k.Kategori_ID, mk.Marka_ID, v.Urun, v.SKU, v.Fiyat
FROM (VALUES
    (N'Biodance Collagen Yüz Maskesi',     'BIO-001', N'Yüz Maskesi',                    N'Biodance',          690.00),
    (N'Biodance Pore Maskesi',             'BIO-002', N'Yüz Maskesi',                    N'Biodance',          640.00),
    (N'Dr.Jart Cicapair Krem',             'DRJ-001', N'Yüz Bakım Setleri',              N'Dr.Jart',          1450.00),
    (N'Dr.Jart Ceramidin Serum',           'DRJ-002', N'Yüz Bakım Setleri',              N'Dr.Jart',          1690.00),
    (N'Benefit Roller Lash Rimel',         'BEN-001', N'Rimeller',                       N'Benefit Cosmetics', 980.00),
    (N'Benefit Brow Kalemi',               'BEN-002', N'Kaş',                            N'Benefit Cosmetics', 890.00),
    (N'Rhode Peptide Lip Treatment',       'RHO-001', N'Lipglosslar',                    N'Rhode',            1150.00),
    (N'Rhode Pocket Allık',                'RHO-002', N'Yüz',                            N'Rhode',            1250.00),
    (N'The Ordinary Niacinamide Serum',    'ORD-001', N'Yüz Bakım Setleri',              N'The Ordinary',      420.00),
    (N'The Ordinary Glycolic Tonik',       'ORD-002', N'Yüz Bakım Setleri',              N'The Ordinary',      560.00),
    (N'Medicube Zero Pore Pad',            'MED-001', N'Yüz Bakım Setleri',              N'Medicube',          890.00),
    (N'Medicube Collagen Gece Maskesi',    'MED-002', N'Yüz Maskesi',                    N'Medicube',          760.00),
    (N'Beauty of Joseon Relief Sun SPF50', 'BOJ-001', N'Güneş Bakımı ve Güneş Kremi',   N'Beauty of Josen',   720.00),
    (N'Beauty of Joseon Dynasty Krem',     'BOJ-002', N'Yüz Bakım Setleri',              N'Beauty of Josen',   980.00),
    (N'Clinique Take The Day Off Balm',    'CLI-001', N'Makyaj Temizleme Jeli',          N'Clinique',         1350.00),
    (N'Clinique Almost Lipstick',          'CLI-002', N'Lipglosslar',                    N'Clinique',         1100.00),
    (N'Anua Heartleaf Temizleme Jeli',     'ANU-001', N'Makyaj Temizleme Jeli',          N'Anua',              640.00),
    (N'Anua Heartleaf Tonik',              'ANU-002', N'Yüz Bakım Setleri',              N'Anua',              780.00),
    (N'Lancome Miceller Su 400ml',         'LAN-001', N'Miceller Su',                    N'Lancome',          1250.00),
    (N'Lancome Idole Parfüm 50ml',         'LAN-002', N'Esans/Parfüm',                   N'Lancome',          3850.00),
    (N'Byoma Moisturising Rich Krem',      'BYO-001', N'Yüz Bakım Setleri',              N'Byoma',             690.00),
    (N'Byoma Duş Jeli',                    'BYO-002', N'Banyo ve Duş Ürünleri',          N'Byoma',             480.00),
    (N'Shiseido Ultimate Sun SPF50',       'SHI-001', N'Güneş Bakımı ve Güneş Kremi',    N'Shiseido',         1950.00),
    (N'Shiseido Ginza Parfüm 50ml',        'SHI-002', N'Esans/Parfüm',                   N'Shiseido',         3600.00),
    (N'Yepoda Wonder Pore Maskesi',        'YEP-001', N'Yüz Maskesi',                    N'Yepoda',            540.00),
    (N'Yepoda Vücut Losyonu',              'YEP-002', N'Vücut Bakımı',                   N'Yepoda',            620.00),
    (N'Estee Lauder Advanced Night Repair','EST-001', N'Yüz Bakım Setleri',              N'Estee Lauder',     3200.00),
    (N'Estee Lauder Beautiful Parfüm',     'EST-002', N'Esans/Parfüm',                   N'Estee Lauder',     3950.00),
    (N'Sensai Far Paleti',                 'SEN-001', N'Far paletleri',                  N'Sensai',           2450.00),
    (N'Sensai Dudak Kalemi',               'SEN-002', N'Dudak Kalemleri',                N'Sensai',           1150.00),
    (N'Gülsha Argan Şampuan',              'GUL-001', N'Sampuanlar',                     N'Gülsha',            180.00),
    (N'Gülsha Saç Spreyi',                 'GUL-002', N'Saç Şekillendirme',              N'Gülsha',            210.00)
) v(Urun, SKU, Kat, Marka, Fiyat)
JOIN dbo.Kategoriler k ON k.Kategori_Adi = v.Kat
JOIN dbo.Markalar mk   ON mk.Marka_Adi  = v.Marka;

-- Ürün-Tedarikçi (her ürüne 1 tedarikçi, çift sıradaki ürünlere 2.)
;WITH t AS (SELECT Tedarikci_ID, ROW_NUMBER() OVER (ORDER BY Tedarikci_ID) AS rn, COUNT(*) OVER () AS adet FROM dbo.Tedarikciler),
      u AS (SELECT Urun_ID, Birim_Fiyat, ROW_NUMBER() OVER (ORDER BY Urun_ID) AS rn FROM dbo.Urunler)
INSERT INTO dbo.UrunTedarikci (Urun_ID, Tedarikci_ID, Tedarik_Fiyati, Teslim_Suresi_Gun)
SELECT u.Urun_ID, t.Tedarikci_ID, CAST(u.Birim_Fiyat * 0.60 AS DECIMAL(18,2)), 3 + u.rn % 6
FROM u JOIN t ON t.rn = (u.rn % t.adet) + 1
UNION ALL
SELECT u.Urun_ID, t.Tedarikci_ID, CAST(u.Birim_Fiyat * 0.63 AS DECIMAL(18,2)), 4 + u.rn % 6
FROM u JOIN t ON t.rn = ((u.rn + 2) % t.adet) + 1
WHERE u.rn % 2 = 0;

-- Depolar (şehir adları Sehirler tablosunda olmalı)
INSERT INTO dbo.Depolar (Depo_Adi, Sehir_ID, Adres)
SELECT v.Depo, s.Sehir_ID, v.Adres
FROM (VALUES
    (N'İstanbul Merkez Depo', N'İstanbul', N'Tuzla Lojistik Merkezi No:12'),
    (N'Berlin Avrupa Depo',   N'Berlin',   N'Logistikpark Str. 8'),
    (N'New York ABD Depo',    N'New York', N'Port Logistics Ave. 5')
) v(Depo, Sehir, Adres)
JOIN dbo.Sehirler s ON s.Sehir_Adi = v.Sehir;

-- Stoklar
INSERT INTO dbo.Stoklar (Depo_ID, Urun_ID, Miktar)
SELECT d.Depo_ID, u.Urun_ID, 800 + ((u.Urun_ID * 37 + d.Depo_ID * 101) % 600)
FROM dbo.Depolar d CROSS JOIN dbo.Urunler u;

-- Açılış stoğu giriş hareketi
INSERT INTO dbo.StokHareketleri (Depo_ID, Urun_ID, Hareket_Tipi, Miktar, Aciklama)
SELECT Depo_ID, Urun_ID, 'Giris', Miktar, N'Açılış stoğu'
FROM dbo.Stoklar;
GO