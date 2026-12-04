USE SatisStok;
GO
CREATE OR ALTER PROCEDURE dbo.sp_SiparisOlustur
    @Musteri_ID INT,
    @Adres_ID   INT,
    @Depo_ID    INT,
    @Calisan_ID INT,
    @Urunler    dbo.UrunListesiTipi READONLY,
    @Siparis_ID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;   -- hata olursa transaction otomatik iptal olsun

    BEGIN TRY
        BEGIN TRAN;

        -- 0) Aynı ürün listede iki kez geldiyse miktarları topla
        DECLARE @Liste TABLE (Urun_ID INT PRIMARY KEY, Miktar INT NOT NULL);
        INSERT INTO @Liste (Urun_ID, Miktar)
        SELECT Urun_ID, SUM(Miktar) FROM @Urunler GROUP BY Urun_ID;

        IF NOT EXISTS (SELECT 1 FROM @Liste)
            THROW 50001, N'Urun listesi bos.', 1;

        -- 1) Temel kontroller
        IF NOT EXISTS (SELECT 1 FROM dbo.MusteriAdresleri
                       WHERE Adres_ID = @Adres_ID AND Musteri_ID = @Musteri_ID)
            THROW 50002, N'Adres bu musteriye ait degil ya da musteri yok.', 1;

        IF EXISTS (SELECT 1 FROM @Liste l
                   LEFT JOIN dbo.Urunler u ON u.Urun_ID = l.Urun_ID AND u.Aktif = 1
                   WHERE u.Urun_ID IS NULL)
            THROW 50003, N'Listede bulunmayan ya da pasif urun var.', 1;

        -- 2) STOK KONTROLÜ + KİLİT
        --    UPDLOCK, HOLDLOCK: bu stok satırlarını transaction bitene kadar
        --    kilitler. Başka sipariş aynı satırı okuyup düşemez, sıra bekler.
        DECLARE @Eksik NVARCHAR(MAX);
        SELECT @Eksik = STRING_AGG(
                   CONCAT(u.Urun_Adi, N' (istenen ', l.Miktar,
                          N', mevcut ', ISNULL(s.Miktar, 0), N')'), N'; ')
        FROM @Liste l
        JOIN dbo.Urunler u ON u.Urun_ID = l.Urun_ID
        LEFT JOIN dbo.Stoklar s WITH (UPDLOCK, HOLDLOCK)
               ON s.Depo_ID = @Depo_ID AND s.Urun_ID = l.Urun_ID
        WHERE ISNULL(s.Miktar, 0) < l.Miktar;

        IF @Eksik IS NOT NULL
        BEGIN
            DECLARE @Mesaj NVARCHAR(2000) = N'Yetersiz stok: ' + @Eksik;
            THROW 50010, @Mesaj, 1;
        END

        -- 3) SİPARİŞ + DETAY (indirim kuralı A: müşterinin indirim oranı)
        DECLARE @Indirim DECIMAL(5,2);
        SELECT @Indirim = IndirimOrani FROM dbo.Musteriler WHERE Musteri_ID = @Musteri_ID;

        INSERT INTO dbo.Siparisler (Musteri_ID, Adres_ID, Depo_ID, Calisan_ID, Durum, Indirim_Orani)
        VALUES (@Musteri_ID, @Adres_ID, @Depo_ID, @Calisan_ID, 'Onaylandi', @Indirim);

        SET @Siparis_ID = SCOPE_IDENTITY();

        -- Fiyat: urunun GÜNCEL fiyatı (Urunler.Birim_Fiyat)
        INSERT INTO dbo.SiparisDetaylari (Siparis_ID, Urun_ID, Miktar, Birim_Fiyat, İndirim_Orani)
        SELECT @Siparis_ID, l.Urun_ID, l.Miktar, u.Birim_Fiyat, @Indirim
        FROM @Liste l JOIN dbo.Urunler u ON u.Urun_ID = l.Urun_ID;

        UPDATE dbo.Siparisler
        SET Toplam_Tutar = (SELECT SUM(Satir_Tutari) FROM dbo.SiparisDetaylari
                            WHERE Siparis_ID = @Siparis_ID)
        WHERE Siparis_ID = @Siparis_ID;

        -- 4) STOK DÜŞ + HAREKET YAZ
        UPDATE s
        SET s.Miktar = s.Miktar - l.Miktar,
            s.Guncelleme_Tarihi = SYSDATETIME()
        FROM dbo.Stoklar s
        JOIN @Liste l ON l.Urun_ID = s.Urun_ID
        WHERE s.Depo_ID = @Depo_ID;

        INSERT INTO dbo.StokHareketleri (Depo_ID, Urun_ID, Hareket_Tipi, Miktar, Siparis_ID, Aciklama)
        SELECT @Depo_ID, Urun_ID, 'Cikis', Miktar, @Siparis_ID, N'Satis cikisi'
        FROM @Liste;

        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        SET @Siparis_ID = NULL;
        THROW;   -- hatayı çağırana aynen ilet
    END CATCH
END;
GO