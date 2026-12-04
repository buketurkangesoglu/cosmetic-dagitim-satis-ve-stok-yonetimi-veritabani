USE SatisStok;
GO

-- Ülkeler
INSERT INTO dbo.Ulkeler (Ulke_Adi, Ulke_Kodu) VALUES
(N'Türkiye','TR'), (N'Amerika Birleşik Devletleri','US'), (N'Fransa','FR'),
(N'Almanya','DE'),(N'İtalya','IT'),(N'Brezilya','BR'),(N'Arjantin','AR'),
(N'Japonya','JP'),(N'Güney Kore','KR'),(N'Mısır','EG'),(N'Fas','MA'),
(N'Avustralya','AU'),(N'Hollanda','NL');

-- Şehirler
INSERT INTO dbo.Sehirler (Ulke_ID, Sehir_Adi)
SELECT u.Ulke_ID, v.Sehir
FROM (VALUES
    ('TR',N'İstanbul'), ('TR',N'Ankara'), ('TR',N'İzmir'),
    ('TR',N'Bursa'),    ('TR',N'Antalya'), ('TR',N'Adana'),('TR',N'Gaziantep'),
    ('US',N'Chicago'),    ('US',N'Los Angeles'), ('US',N'New Jersey'),('US',N'New York'),
    ('US',N'Texas'),('US',N'Washington'), ('FR',N'Bordeaux'),('FR',N'Lyon'), ('FR',N'Marseille'),('FR',N'Paris'),
   ('DE',N'Berlin'),('DE',N'Düsseldorf'), ('DE',N'Frankfurt'),('DE',N'Hamburg'),('DE',N'Köln'),('DE',N'Münih'),
   ('IT',N'Floransa'),('IT',N'Milano'), ('IT',N'Napoli'),('IT',N'Roma'),('BR',N'Brasília'),('BR',N'Rio de Janeiro'),
   ('AR',N'Buenos Aires'),('AR',N'Córdoba'),('JP',N'Osaka'),('JP',N'Tokyo'), ('JP',N'Yokohama'),('KR',N'Busan'),
   ('KR',N'Seongnam'),('KR',N'Seul'),('EG',N'İskenderiye'),('EG',N'Kahire'),('EG',N'Şarm El-Şeyh'),('MA',N'Kazablanka'),
   ('MA',N'Marakeş'),('AU',N'Canberra'),('AU',N'Melbourne'),('AU',N'Sydney'),('NL',N'Amsterdam'),('NL',N'Den Haag'),('NL',N'Rotterdam')


) v(Kod, Sehir)
JOIN dbo.Ulkeler u ON u.Ulke_Kodu = v.Kod;

-- Ana kategoriler
INSERT INTO dbo.Kategoriler (Ust_Kategori_ID, Kategori_Adi) VALUES
(NULL, N'Cilt Bakımı'), (NULL, N'Makyaj'), (NULL, N'Saç'), (NULL, N'Vücut ve Banyo'),(NULL, N'Parfüm');

-- Alt kategoriler (2. seviye)
INSERT INTO dbo.Kategoriler (Ust_Kategori_ID, Kategori_Adi)
SELECT k.Kategori_ID, v.Alt
FROM (VALUES
    (N'Cilt Bakımı',N'Güneş Bakımı ve Güneş Kremi'), (N'Cilt Bakımı',N'Makyaj Temizleyici ve Arındırıcı'), (N'Cilt Bakımı',N'Yüz Bakım Setleri'), (N'Cilt Bakımı',N'Yüz Maskesi'),
    (N'Makyaj',N'Dudak'),(N'Makyaj',N'Göz'), (N'Makyaj',N'Kaş'), (N'Makyaj',N'Makyaj Fırçaları ve Süngerleri'), (N'Makyaj',N'Yüz'),  
    (N'Saç',N'Saç Şekillendirme'), (N'Saç',N'Sampuanlar'),
    (N'Vücut ve Banyo',N'Banyo ve Duş Ürünleri'), (N'Vücut ve Banyo',N'Vücut Bakımı'),
    (N'Parfüm',N'Esans/Parfüm'), (N'Parfüm',N'Mum ve Oda Kokusu'),(N'Parfüm',N'Niş Parfüm')


) v(Ust, Alt)
JOIN dbo.Kategoriler k ON k.Kategori_Adi = v.Ust AND k.Ust_Kategori_ID IS NULL;

-- 3. seviye (recursive CTE'yi sınamak için)
INSERT INTO dbo.Kategoriler (Ust_Kategori_ID, Kategori_Adi)
SELECT k.Kategori_ID, v.Alt
FROM (VALUES
    (N'Makyaj Temizleyici ve Arındırıcı',N'Makyaj Temizleme Jeli'), (N'Makyaj Temizleyici ve Arındırıcı',N'Miceller Su'),
    (N'Dudak',N'Dudak Kalemi'),(N'Dudak',N'Lipglosslar'),
    (N'Göz',N'Far paletleri'),(N'Göz',N'Rimeller')

) v(Ust, Alt)
JOIN dbo.Kategoriler k ON k.Kategori_Adi = v.Ust;

-- Marka
INSERT INTO dbo.Markalar (Marka_Adi) VALUES
(N'Anua'), (N'Beauty of Josen'), (N'Benefit Cosmetics'), (N'Biodance'), (N'Byoma'),
(N'Clinique'), (N'Dr.Jart'), (N'Estee Lauder'), (N'Gülsha'), (N'Lancome'),
(N'Medicube'), (N'Rhode'), (N'Sensai'),(N'Shiseido'),(N'The Ordinary'),(N'Yepoda');

-- Tedarikçiler
INSERT INTO dbo.Tedarikciler (Firma_Adi, Yetkili_Kisi, Email, Telefon, Sehir_ID)
SELECT v.Firma, v.Yetkili, v.Email, v.Tel, s.Sehir_ID
FROM (VALUES
    (N'ELCA Kozmetik', N'Özge Işık', 'info@elcakozmetik.example', '02122220001', N'İstanbul'),
    (N'Korendy',  N'Ayşe Güleç',    'info@korendy.example',   '02322219002', N'İzmir'),
    (N'GlobalCare',    N'Hande Baladın',      'info@globalcare.example',     '03123330003', N'Ankara'),
    (N'Arcon Kozmetik',    N'Elif Şahin',    'info@arconkozmetik.example',  '03344440588', N'Bursa'),
    (N'BEAUTY Cosmetics',   N'Cem Öztekin',    'info@beautycosmetic.example',     '02428880007', N'Antalya')
) v(Firma, Yetkili, Email, Tel, Sehir)
JOIN dbo.Sehirler s ON s.Sehir_Adi = v.Sehir;

-- Departmanlar
INSERT INTO dbo.Departmanlar (Departman_Adi) VALUES
(N'IT'), (N'Satış'), (N'Depo Operasyonları'),(N'Muhasebe'),(N'Finans'),(N'Müşteri Hizmetleri');

-- Çalışanlar: yöneticilerin tanımı  (Yonetici_ID otomatik olacağından boş)
INSERT INTO dbo.Calisanlar (Departman_ID, Yonetici_ID, Ad, Soyad, Email, Ise_Giris_Tarihi)
SELECT d.Departman_ID, NULL, v.Ad, v.Soyad, v.Email, v.Giris
FROM (VALUES
    (N'IT', N'Kemal',  N'Arslan', 'kemal.arslan@firma.example',  '2017-03-05'),
    (N'Satış', N'David',  N'Urdenata',  'david.urdenata@firma.example',   '2018-03-25'),
    (N'Depo Operasyonları', N'Murat', N'Yılmaz',  'murat.yılmaz@firma.example',  '2023-09-09'),
    (N'Muhasebe', N'Özlem',  N'Kırgız',    'ozlem.kirgiz@firma.example','2018-05-13'),
    (N'Finans', N'Zeynep',  N'Acıbuca',    'zeynep.acibuca@firma.example','2020-11-11'),
    (N'Müşteri Hizmetleri',N'Şükran',  N'Yıldız',    'sukran.yildiz@firma.example','2025-07-17')

) v(Dep, Ad, Soyad, Email, Giris)
JOIN dbo.Departmanlar d ON d.Departman_Adi = v.Dep;

-- Çalışanlar: yöneticisine bağlı ekip
INSERT INTO dbo.Calisanlar (Departman_ID, Yonetici_ID, Ad, Soyad, Email, Ise_Giris_Tarihi)
SELECT d.Departman_ID, m.Calisan_ID, v.Ad, v.Soyad, v.Email, v.Giris
FROM (VALUES
    (N'IT', 'kemal.arslan@firma.example', N'Türkan',  N'Gesoğlu', 'turkan.gesoglu@firma.example',  '2020-01-05'),
    (N'IT', 'kemal.arslan@firma.example', N'Selin',  N'Cesur',  'selin.cesur@firma.example',   '2024-06-17'),
    (N'IT', 'kemal.arslan@firma.example', N'Mert',   N'Güneş',  'mert.gunes@firma.example',    '2023-02-20'),
    (N'Satış', 'david.urdenata@firma.example', N'Victor',  N'Bastos',  'victor.bastos@firma.example',   '2022-09-23'),
    (N'Satış', 'david.urdenata@firma.example', N'Oğuzhan',   N'Yeter',  'oguzhan.yeter@firma.example',    '2019-04-15'),
    (N'Satış', 'david.urdenata@firma.example', N'Ayşe',   N'Kilitkol',  'ayse.kilitkol@firma.example',    '2025-10-15'),
    (N'Satış', 'david.urdenata@firma.example', N'Houda',   N'Mabriki',  'houda.mabriki@firma.example',    '2023-08-25'),
    (N'Satış', 'david.urdenata@firma.example', N'Güneş',   N'Salihli',  'gunes.salihli@firma.example',    '2024-09-22'),
    (N'Depo Operasyon', 'murat.yilmaz@firma.example', N'Mehmet', N'Yeşil', 'mehmet.yesil@firma.example', '2018-11-22'),
    (N'Depo Operasyon', 'murat.yilmaz@firma.example', N'Emre',    N'Kocatürk',  'emre.kocaturk@firma.example','2022-02-14'),
    (N'Depo Operasyon', 'murat.yilmaz@firma.example', N'Hasancan',    N'Kaya',  'hasancan.kaya@firma.example','2020-03-27'),
    (N'Muhasebe', 'ozlem.kirgiz@firma.example', N'Gülay',    N'Sarışın',  'gulay.sarisin@firma.example','2021-10-15'),
    (N'Muhasebe', 'ozlem.kirgiz@firma.example', N'Sevim',    N'Günay',  'sevim.gunay@firma.example','2025-02-22'),
    (N'Finans', 'zeynep.acibuca@firma.example', N'Duygu', N'Çevikkol', 'duygu.cevikkol@firma.example', '2026-03-14'),
    (N'Finans', 'zeynep.acibuca@firma.example', N'Umay', N'Tarhan', 'umay.tarhan@firma.example', '2026-04-05'),
    (N'Finans', 'zeynep.acibuca@firma.example', N'Burak', N'Yeşilyurt', 'burak.yesilyurt@firma.example', '2025-06-05'),
    (N'Müşteri Hizmetleri', 'sukran.yildiz@firma.example', N'Pınar',   N'Beyaz', 'pinar.beyaz@firma.example', '2020-11-06'),
    (N'Müşteri Hizmetleri', 'sukran.yildiz@firma.example', N'Cemal',   N'Doğangil', 'cemal.dogangil@firma.example', '2023-02-26'),
    (N'Müşteri Hizmetleri', 'sukran.yildiz@firma.example', N'Makbule',   N'Kral', 'makbule.kral@firma.example', '2004-02-26'),
    (N'Müşteri Hizmetleri', 'sukran.yildiz@firma.example', N'Burhan',   N'Altıntop', 'burhan.altintop@firma.example', '2009-08-02'),
    (N'Müşteri Hizmetleri', 'sukran.yildiz@firma.example', N'İzzet',   N'Peynir', 'izzet.peynir@firma.example', '2010-05-18'),
    (N'Müşteri Hizmetleri', 'sukran.yildiz@firma.example', N'Güney',   N'Uzan', 'guney.uzan@firma.example', '2024-03-12')


)  v(Dep, YoneticiEmail, Ad, Soyad, Email, Giris)
JOIN dbo.Departmanlar d ON d.Departman_Adi = v.Dep
JOIN dbo.Calisanlar m   ON m.Email = v.YoneticiEmail
GO


-- Müşteriler (80 adet; her 4. müşteri Kurumsal %10, her 7. müşteri %5 indirimli)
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
    (N'Beauty of Joseon Relief Sun SPF50', 'BOJ-001', N'Güneş Bakımı ve Güneş Kremi',    N'Beauty of Josen',   720.00),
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

SET XACT_ABORT ON;
BEGIN TRAN;

-- Güvenlik: sipariş verisi varsa tekrar çalıştırmayı engeller
IF EXISTS (SELECT 1 FROM dbo.Siparisler)
    THROW 50001, N'Siparisler zaten dolu. Bu blok yalnizca bos veritabaninda calistirilmalidir.', 1;

-- 1) SİPARİŞLER 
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
INSERT INTO dbo.SiparisDetaylari (Siparis_ID, Urun_ID, Miktar, Birim_Fiyat, İndirim_Orani)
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
INSERT INTO dbo.Odemeler (Siparis_ID, Tutar, Odeme_Sekli, Durum, Odeme_Tarihi)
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
INSERT INTO dbo.Kargolar (Siparis_ID, Kargo_Firmasi, Takip_No, Durum, Kargoya_Verilme_Tarihi, Teslim_Tarihi)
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
INSERT INTO dbo.Iadeler (Detay_ID, Depo_ID, Miktar, Iade_Sebebi, Iade_Tarihi)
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