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
GO