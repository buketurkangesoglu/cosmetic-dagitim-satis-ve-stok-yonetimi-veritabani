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
    (N'Müşteri Hizmetleri', 'sukran.yildiz@firma.example', N'Güney',   N'Uzan', 'guney.uzan@firma.example', '2024-03-12'),
)  v(Dep, YoneticiEmail, Ad, Soyad, Email, Giris)
JOIN dbo.Departmanlar d ON d.Departman_Adi = v.Dep
JOIN dbo.Calisanlar m   ON m.Email = v.YoneticiEmail;
GO