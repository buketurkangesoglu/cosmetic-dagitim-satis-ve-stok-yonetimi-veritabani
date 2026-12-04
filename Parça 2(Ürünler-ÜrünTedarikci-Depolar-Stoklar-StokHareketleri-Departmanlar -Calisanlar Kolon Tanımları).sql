USE SatisStok;
GO

-- Yeniden çalıştırabilme için DROP TABLE--
DROP TABLE IF EXISTS dbo.StokHareketleri;
DROP TABLE IF EXISTS dbo.Stoklar;
DROP TABLE IF EXISTS dbo.UrunTedarikci;
DROP TABLE IF EXISTS dbo.Calisanlar;
DROP TABLE IF EXISTS dbo.Departmanlar;
DROP TABLE IF EXISTS dbo.Depolar;
DROP TABLE IF EXISTS dbo.Urunler;
GO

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
GO