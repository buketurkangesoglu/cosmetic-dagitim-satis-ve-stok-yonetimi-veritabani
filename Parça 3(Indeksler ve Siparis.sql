USE SatisStok;
GO

DROP TABLE IF EXISTS dbo.FiyatGecmisi;
DROP TABLE IF EXISTS dbo.Iadeler;
DROP TABLE IF EXISTS dbo.Kargolar;
DROP TABLE IF EXISTS dbo.Odemeler;
DROP TABLE IF EXISTS dbo.SiparisDetaylari;
DROP TABLE IF EXISTS dbo.Siparisler;
GO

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