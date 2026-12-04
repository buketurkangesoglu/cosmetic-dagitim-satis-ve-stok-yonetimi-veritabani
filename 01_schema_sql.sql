USE SatisStok;
GO


DROP TABLE IF EXISTS dbo.MusteriAdresleri;
DROP TABLE IF EXISTS dbo.Tedarikciler;
DROP TABLE IF EXISTS dbo.Musteriler;
DROP TABLE IF EXISTS dbo.Sehirler;
DROP TABLE IF EXISTS dbo.Ulkeler;
DROP TABLE IF EXISTS dbo.Kategoriler;
DROP TABLE IF EXISTS dbo.Markalar;
GO

CREATE TABLE dbo.Ulkeler (
    UlkeID   INT IDENTITY(1,1) CONSTRAINT PK_Ulkeler PRIMARY KEY,
    UlkeAdi  NVARCHAR(100) NOT NULL CONSTRAINT UQ_Ulkeler_Ad UNIQUE,
    UlkeKodu CHAR(2)       NOT NULL CONSTRAINT UQ_Ulkeler_Kod UNIQUE
);

CREATE TABLE dbo.Sehirler (
    SehirID  INT IDENTITY(1,1) CONSTRAINT PK_Sehirler PRIMARY KEY,
    UlkeID   INT NOT NULL CONSTRAINT FK_Sehirler_Ulkeler REFERENCES dbo.Ulkeler(UlkeID),
    SehirAdi NVARCHAR(100) NOT NULL,
    CONSTRAINT UQ_Sehirler UNIQUE (UlkeID, SehirAdi)
);

CREATE TABLE dbo.Musteriler (
    MusteriID    INT IDENTITY(1,1) CONSTRAINT PK_Musteriler PRIMARY KEY,
    Ad           NVARCHAR(100) NOT NULL,
    Soyad        NVARCHAR(100) NULL,
    FirmaAdi     NVARCHAR(200) NULL,
    Email        NVARCHAR(200) NOT NULL CONSTRAINT UQ_Musteriler_Email UNIQUE,
    Telefon      NVARCHAR(30)  NULL,
    MusteriTipi  VARCHAR(10)   NOT NULL CONSTRAINT DF_Musteriler_Tip DEFAULT 'Bireysel'
                 CONSTRAINT CK_Musteriler_Tip CHECK (MusteriTipi IN ('Bireysel','Kurumsal')),
    IndirimOrani DECIMAL(5,2)  NOT NULL CONSTRAINT DF_Musteriler_Indirim DEFAULT 0
                 CONSTRAINT CK_Musteriler_Indirim CHECK (IndirimOrani BETWEEN 0 AND 50),
    KayitTarihi  DATETIME2(0)  NOT NULL CONSTRAINT DF_Musteriler_Kayit DEFAULT SYSDATETIME(),
    Aktif        BIT           NOT NULL CONSTRAINT DF_Musteriler_Aktif DEFAULT 1
);

CREATE TABLE dbo.MusteriAdresleri (
    AdresID     INT IDENTITY(1,1) CONSTRAINT PK_MusteriAdresleri PRIMARY KEY,
    MusteriID   INT NOT NULL CONSTRAINT FK_MusteriAdresleri_Musteriler REFERENCES dbo.Musteriler(MusteriID),
    SehirID     INT NOT NULL CONSTRAINT FK_MusteriAdresleri_Sehirler REFERENCES dbo.Sehirler(SehirID),
    AdresBasligi NVARCHAR(50)  NOT NULL CONSTRAINT DF_MusteriAdresleri_Baslik DEFAULT N'Ev',
    AdresSatiri NVARCHAR(300) NOT NULL,
    PostaKodu   VARCHAR(10)   NULL,
    VarsayilanMi BIT          NOT NULL CONSTRAINT DF_MusteriAdresleri_Varsayilan DEFAULT 0
);

CREATE TABLE dbo.Kategoriler (
    KategoriID    INT IDENTITY(1,1) CONSTRAINT PK_Kategoriler PRIMARY KEY,
    UstKategoriID INT NULL CONSTRAINT FK_Kategoriler_Ust REFERENCES dbo.Kategoriler(KategoriID),
    KategoriAdi   NVARCHAR(100) NOT NULL,
    CONSTRAINT UQ_Kategoriler UNIQUE (UstKategoriID, KategoriAdi),
    CONSTRAINT CK_Kategoriler_KendiUst CHECK (UstKategoriID IS NULL OR UstKategoriID <> KategoriID)
);

CREATE TABLE dbo.Markalar (
    MarkaID  INT IDENTITY(1,1) CONSTRAINT PK_Markalar PRIMARY KEY,
    MarkaAdi NVARCHAR(100) NOT NULL CONSTRAINT UQ_Markalar_Ad UNIQUE
);

CREATE TABLE dbo.Tedarikciler (
    TedarikciID  INT IDENTITY(1,1) CONSTRAINT PK_Tedarikciler PRIMARY KEY,
    FirmaAdi     NVARCHAR(200) NOT NULL CONSTRAINT UQ_Tedarikciler_Firma UNIQUE,
    YetkiliKisi  NVARCHAR(100) NULL,
    Email        NVARCHAR(200) NULL,
    Telefon      NVARCHAR(30)  NULL,
    SehirID      INT NULL CONSTRAINT FK_Tedarikciler_Sehirler REFERENCES dbo.Sehirler(SehirID),
    Aktif        BIT NOT NULL CONSTRAINT DF_Tedarikciler_Aktif DEFAULT 1
);

CREATE TABLE dbo.Urunler (
    Urun_ID          INT IDENTITY(1,1) CONSTRAINT PK_Urunler PRIMARY KEY,
    Kategori_ID      INT NOT NULL CONSTRAINT FK_Urunler_Kategoriler REFERENCES dbo.Kategoriler(Kategori_ID),
    Marka_ID         INT NOT NULL CONSTRAINT FK_Urunler_Markalar REFERENCES dbo.Markalar(Marka_ID),
    Urun_Adi         NVARCHAR(200) NOT NULL,
    SKU              VARCHAR(30)   NOT NULL CONSTRAINT UQ_Urunler_SKU UNIQUE,
    Birim_Fiyat      DECIMAL(18,2) NOT NULL CONSTRAINT CK_Urunler_Fiyat CHECK (Birim_Fiyat >= 0),
    Aktif            BIT           NOT NULL CONSTRAINT DF_Urunler_Aktif DEFAULT 1,
    Olusturma_Tarihi DATETIME2(0)  NOT NULL CONSTRAINT DF_Urunler_Olusturma DEFAULT SYSDATETIME()
);

CREATE TABLE dbo.UrunTedarikci (
    Urun_ID         INT NOT NULL CONSTRAINT FK_UrunTedarikci_Urunler REFERENCES dbo.Urunler(Urun_ID),
    Tedarikci_ID    INT NOT NULL CONSTRAINT FK_UrunTedarikci_Tedarikciler REFERENCES dbo.Tedarikciler(Tedarikci_ID),
    Tedarik_Fiyati  DECIMAL(18,2) NOT NULL CONSTRAINT CK_UrunTedarikci_Fiyat CHECK (Tedarik_Fiyati >= 0),
    Teslim_Suresi_Gun INT NOT NULL CONSTRAINT DF_UrunTedarikci_Teslim DEFAULT 7
                      CONSTRAINT CK_UrunTedarikci_Teslim CHECK (Teslim_Suresi_Gun >= 0),
    CONSTRAINT PK_UrunTedarikci PRIMARY KEY (Urun_ID, Tedarikci_ID)
);

CREATE TABLE dbo.Depolar (
    Depo_ID   INT IDENTITY(1,1) CONSTRAINT PK_Depolar PRIMARY KEY,
    Depo_Adi  NVARCHAR(100) NOT NULL CONSTRAINT UQ_Depolar_Ad UNIQUE,
    Sehir_ID  INT NOT NULL CONSTRAINT FK_Depolar_Sehirler REFERENCES dbo.Sehirler(Sehir_ID),
    Adres     NVARCHAR(300) NULL,
    Aktif     BIT NOT NULL CONSTRAINT DF_Depolar_Aktif DEFAULT 1
);

CREATE TABLE dbo.Stoklar (
    Depo_ID  INT NOT NULL CONSTRAINT FK_Stoklar_Depolar REFERENCES dbo.Depolar(Depo_ID),
    Urun_ID  INT NOT NULL CONSTRAINT FK_Stoklar_Urunler REFERENCES dbo.Urunler(Urun_ID),
    Miktar   INT NOT NULL CONSTRAINT DF_Stoklar_Miktar DEFAULT 0
             CONSTRAINT CK_Stoklar_Miktar CHECK (Miktar >= 0),
    Guncelleme_Tarihi DATETIME2(0) NOT NULL CONSTRAINT DF_Stoklar_Guncelleme DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Stoklar PRIMARY KEY (Depo_ID, Urun_ID)
);

CREATE TABLE dbo.StokHareketleri (
    Hareket_ID     BIGINT IDENTITY(1,1) CONSTRAINT PK_StokHareketleri PRIMARY KEY,
    Depo_ID        INT NOT NULL CONSTRAINT FK_StokHareketleri_Depolar REFERENCES dbo.Depolar(Depo_ID),
    Urun_ID        INT NOT NULL CONSTRAINT FK_StokHareketleri_Urunler REFERENCES dbo.Urunler(Urun_ID),
    Hareket_Tipi   VARCHAR(10) NOT NULL
                   CONSTRAINT CK_StokHareketleri_Tip CHECK (Hareket_Tipi IN ('Giris','Cikis')),
    Miktar         INT NOT NULL CONSTRAINT CK_StokHareketleri_Miktar CHECK (Miktar > 0),
    Siparis_ID     INT NULL,   -- FK Parça 3'te eklenecek
    Iade_ID        INT NULL,   -- FK Parça 3'te eklenecek
    Aciklama       NVARCHAR(200) NULL,
    Hareket_Tarihi DATETIME2(0) NOT NULL CONSTRAINT DF_StokHareketleri_Tarih DEFAULT SYSDATETIME()
);

CREATE TABLE dbo.Departmanlar (
    Departman_ID  INT IDENTITY(1,1) CONSTRAINT PK_Departmanlar PRIMARY KEY,
    Departman_Adi NVARCHAR(100) NOT NULL CONSTRAINT UQ_Departmanlar_Ad UNIQUE
);

CREATE TABLE dbo.Calisanlar (
    Calisan_ID      INT IDENTITY(1,1) CONSTRAINT PK_Calisanlar PRIMARY KEY,
    Departman_ID    INT NOT NULL CONSTRAINT FK_Calisanlar_Departmanlar REFERENCES dbo.Departmanlar(Departman_ID),
    Yonetici_ID     INT NULL CONSTRAINT FK_Calisanlar_Yonetici REFERENCES dbo.Calisanlar(Calisan_ID),
    Ad              NVARCHAR(100) NOT NULL,
    Soyad           NVARCHAR(100) NOT NULL,
    Email           NVARCHAR(200) NOT NULL CONSTRAINT UQ_Calisanlar_Email UNIQUE,
    Ise_Giris_Tarihi DATE NOT NULL CONSTRAINT DF_Calisanlar_Giris DEFAULT CAST(SYSDATETIME() AS DATE),
    Aktif           BIT NOT NULL CONSTRAINT DF_Calisanlar_Aktif DEFAULT 1,
    CONSTRAINT CK_Calisanlar_KendiYonetici CHECK (Yonetici_ID IS NULL OR Yonetici_ID <> Calisan_ID)
);

CREATE TABLE dbo.Siparisler (
    Siparis_ID      INT IDENTITY(1,1) CONSTRAINT PK_Siparisler PRIMARY KEY,
    Musteri_ID      INT NOT NULL CONSTRAINT FK_Siparisler_Musteriler REFERENCES dbo.Musteriler(Musteri_ID),
    Adres_ID        INT NOT NULL CONSTRAINT FK_Siparisler_Adresler REFERENCES dbo.MusteriAdresleri(Adres_ID),
    Depo_ID         INT NOT NULL CONSTRAINT FK_Siparisler_Depolar REFERENCES dbo.Depolar(Depo_ID),
    Calisan_ID      INT NOT NULL CONSTRAINT FK_Siparisler_Calisanlar REFERENCES dbo.Calisanlar(Calisan_ID),
    Siparis_Tarihi  DATETIME2(0) NOT NULL CONSTRAINT DF_Siparisler_Tarih DEFAULT SYSDATETIME(),
    Durum           VARCHAR(15) NOT NULL CONSTRAINT DF_Siparisler_Durum DEFAULT 'Beklemede'
                    CONSTRAINT CK_Siparisler_Durum CHECK (Durum IN ('Beklemede','Onaylandi','Iptal','Tamamlandi')),
    Indirim_Orani   DECIMAL(5,2) NOT NULL CONSTRAINT DF_Siparisler_Indirim DEFAULT 0
                    CONSTRAINT CK_Siparisler_Indirim CHECK (Indirim_Orani BETWEEN 0 AND 50),
    Toplam_Tutar    DECIMAL(18,2) NOT NULL CONSTRAINT DF_Siparisler_Toplam DEFAULT 0
                    CONSTRAINT CK_Siparisler_Toplam CHECK (Toplam_Tutar >= 0)
);

CREATE TABLE dbo.SiparisDetaylari (
    Detay_ID     INT IDENTITY(1,1) CONSTRAINT PK_SiparisDetaylari PRIMARY KEY,
    Siparis_ID   INT NOT NULL CONSTRAINT FK_SiparisDetaylari_Siparisler REFERENCES dbo.Siparisler(Siparis_ID),
    Urun_ID      INT NOT NULL CONSTRAINT FK_SiparisDetaylari_Urunler REFERENCES dbo.Urunler(Urun_ID),
    Miktar       INT NOT NULL CONSTRAINT CK_SiparisDetaylari_Miktar CHECK (Miktar > 0),
    Birim_Fiyat  DECIMAL(18,2) NOT NULL CONSTRAINT CK_SiparisDetaylari_Fiyat CHECK (Birim_Fiyat >= 0),
    Indirim_Orani DECIMAL(5,2) NOT NULL CONSTRAINT DF_SiparisDetaylari_Indirim DEFAULT 0
                  CONSTRAINT CK_SiparisDetaylari_Indirim CHECK (Indirim_Orani BETWEEN 0 AND 50),
    Satir_Tutari AS (CAST(Miktar * Birim_Fiyat * (1 - Indirim_Orani / 100.0) AS DECIMAL(18,2))) PERSISTED,
    CONSTRAINT UQ_SiparisDetaylari UNIQUE (Siparis_ID, Urun_ID)
);

CREATE TABLE dbo.Odemeler (
    Odeme_ID     INT IDENTITY(1,1) CONSTRAINT PK_Odemeler PRIMARY KEY,
    Siparis_ID   INT NOT NULL CONSTRAINT FK_Odemeler_Siparisler REFERENCES dbo.Siparisler(Siparis_ID),
    Tutar        DECIMAL(18,2) NOT NULL CONSTRAINT CK_Odemeler_Tutar CHECK (Tutar > 0),
    Odeme_Yontemi VARCHAR(20) NOT NULL CONSTRAINT CK_Odemeler_Yontem CHECK (Odeme_Yontemi IN ('Hediye Karti','KrediKarti','Havale','Kapida Nakit Ödeme')),
    Durum        VARCHAR(15) NOT NULL CONSTRAINT DF_Odemeler_Durum DEFAULT 'Bekliyor'
                 CONSTRAINT CK_Odemeler_Durum CHECK (Durum IN ('Bekliyor','Tamamlandi','Basarisiz')),
    Odeme_Tarihi DATETIME2(0) NOT NULL CONSTRAINT DF_Odemeler_Tarih DEFAULT SYSDATETIME()
);

CREATE TABLE dbo.Kargolar (
    Kargo_ID       INT IDENTITY(1,1) CONSTRAINT PK_Kargolar PRIMARY KEY,
    Siparis_ID     INT NOT NULL CONSTRAINT FK_Kargolar_Siparisler REFERENCES dbo.Siparisler(Siparis_ID),
    Kargo_Firmasi  NVARCHAR(100) NOT NULL,
    Takip_No       VARCHAR(50) NULL CONSTRAINT UQ_Kargolar_Takip UNIQUE,
    Durum          VARCHAR(15) NOT NULL CONSTRAINT DF_Kargolar_Durum DEFAULT 'Hazirlaniyor'
                   CONSTRAINT CK_Kargolar_Durum CHECK (Durum IN ('Hazirlaniyor','Kargoda','TeslimEdildi')),
    Kargoya_Verilis_Tarihi DATETIME2(0) NULL,
    Teslim_Tarihi  DATETIME2(0) NULL,
    CONSTRAINT CK_Kargolar_Tarih CHECK (Teslim_Tarihi IS NULL OR Kargoya_Verilis_Tarihi IS NULL OR Teslim_Tarihi >= Kargoya_Verilis_Tarihi)
);

CREATE TABLE dbo.Iadeler (
    Iade_ID      INT IDENTITY(1,1) CONSTRAINT PK_Iadeler PRIMARY KEY,
    Detay_ID     INT NOT NULL CONSTRAINT FK_Iadeler_SiparisDetaylari REFERENCES dbo.SiparisDetaylari(Detay_ID),
    Depo_ID      INT NOT NULL CONSTRAINT FK_Iadeler_Depolar REFERENCES dbo.Depolar(Depo_ID),
    Miktar       INT NOT NULL CONSTRAINT CK_Iadeler_Miktar CHECK (Miktar > 0),
    Neden        NVARCHAR(200) NULL,
    Iade_Tarihi  DATETIME2(0) NOT NULL CONSTRAINT DF_Iadeler_Tarih DEFAULT SYSDATETIME()
);

CREATE TABLE dbo.FiyatGecmisi (
    Fiyat_ID      INT IDENTITY(1,1) CONSTRAINT PK_FiyatGecmisi PRIMARY KEY,
    Urun_ID       INT NOT NULL CONSTRAINT FK_FiyatGecmisi_Urunler REFERENCES dbo.Urunler(Urun_ID),
    Eski_Fiyat    DECIMAL(18,2) NOT NULL,
    Yeni_Fiyat    DECIMAL(18,2) NOT NULL,
    Degisim_Tarihi DATETIME2(0) NOT NULL CONSTRAINT DF_FiyatGecmisi_Tarih DEFAULT SYSDATETIME(),
    Degistiren_Kullanici NVARCHAR(128) NOT NULL CONSTRAINT DF_FiyatGecmisi_Kullanici DEFAULT SUSER_SNAME()
);
GO

-- StokHareketleri icin ertelenen FK'ler
ALTER TABLE dbo.StokHareketleri ADD CONSTRAINT FK_StokHareketleri_Siparisler
    FOREIGN KEY (Siparis_ID) REFERENCES dbo.Siparisler(Siparis_ID);
ALTER TABLE dbo.StokHareketleri ADD CONSTRAINT FK_StokHareketleri_Iadeler
    FOREIGN KEY (Iade_ID) REFERENCES dbo.Iadeler(Iade_ID);
GO

-- Indeksler
CREATE INDEX IX_Siparisler_Musteri   ON dbo.Siparisler(Musteri_ID);
CREATE INDEX IX_Siparisler_Tarih     ON dbo.Siparisler(Siparis_Tarihi) INCLUDE (Adres_ID, Toplam_Tutar, Calisan_ID);
CREATE INDEX IX_SiparisDetaylari_Urun ON dbo.SiparisDetaylari(Urun_ID) INCLUDE (Siparis_ID, Miktar, Satir_Tutari);
CREATE INDEX IX_Odemeler_Siparis     ON dbo.Odemeler(Siparis_ID, Durum);
CREATE INDEX IX_Kargolar_Siparis     ON dbo.Kargolar(Siparis_ID, Durum);
CREATE INDEX IX_Iadeler_Detay        ON dbo.Iadeler(Detay_ID);
CREATE INDEX IX_StokHareketleri_UrunDepo ON dbo.StokHareketleri(Urun_ID, Depo_ID, Hareket_Tarihi);
CREATE INDEX IX_Urunler_Kategori     ON dbo.Urunler(Kategori_ID);
CREATE INDEX IX_MusteriAdresleri_Musteri ON dbo.MusteriAdresleri(Musteri_ID, Sehir_ID);
CREATE INDEX IX_FiyatGecmisi_Urun    ON dbo.FiyatGecmisi(Urun_ID, Degisim_Tarihi);
GO