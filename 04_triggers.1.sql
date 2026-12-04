USE SatisStok;
GO

-- Trigger 1: fiyat değişince FiyatGecmisi'ne yaz
CREATE OR ALTER TRIGGER dbo.trg_Urunler_FiyatDegisim
ON dbo.Urunler
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT UPDATE(Birim_Fiyat) RETURN;

    -- inserted = yeni değerler, deleted = eski değerler (çok satırlı UPDATE'te hepsi gelir)
    INSERT INTO dbo.FiyatGecmisi (Urun_ID, Eski_Fiyat, Yeni_Fiyat, Degisim_Tarihi, Degistiren_Kullanici)
    SELECT i.Urun_ID, d.Birim_Fiyat, i.Birim_Fiyat, SYSDATETIME(), SUSER_SNAME()
    FROM inserted i
    JOIN deleted d ON d.Urun_ID = i.Urun_ID
    WHERE i.Birim_Fiyat <> d.Birim_Fiyat;   -- fiyatı değişmeyen satırlar loglanmaz
END;
GO

-- Trigger 2: iade girilince stoğa ekle, hareket yaz; fazla iadeyi engelle
CREATE OR ALTER TRIGGER dbo.trg_Iadeler_StokIade
ON dbo.Iadeler
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Kontrol: bu satırın toplam iadesi (eskiler + yeniler) satılan miktarı aşıyor mu?
    IF EXISTS (
        SELECT 1
        FROM dbo.SiparisDetaylari sd
        WHERE sd.Detay_ID IN (SELECT Detay_ID FROM inserted)
          AND (SELECT SUM(Miktar) FROM dbo.Iadeler WHERE Detay_ID = sd.Detay_ID) > sd.Miktar
    )
    BEGIN
        ;THROW 50020, N'Iade miktari satilan miktari asiyor.', 1;
    END

    -- Stoğa geri ekle (aynı depo+ürün birden çok iadede olabilir, o yüzden grupla)
    UPDATE st
    SET st.Miktar = st.Miktar + x.Toplam,
        st.Guncelleme_Tarihi = SYSDATETIME()
    FROM dbo.Stoklar st
    JOIN (SELECT i.Depo_ID, sd.Urun_ID, SUM(i.Miktar) AS Toplam
          FROM inserted i
          JOIN dbo.SiparisDetaylari sd ON sd.Detay_ID = i.Detay_ID
          GROUP BY i.Depo_ID, sd.Urun_ID) x
      ON x.Depo_ID = st.Depo_ID AND x.Urun_ID = st.Urun_ID;

    -- Giriş hareketi yaz
    INSERT INTO dbo.StokHareketleri (Depo_ID, Urun_ID, Hareket_Tipi, Miktar, Iade_ID, Aciklama)
    SELECT i.Depo_ID, sd.Urun_ID, 'Giris', i.Miktar, i.Iade_ID, N'Musteri iadesi'
    FROM inserted i
    JOIN dbo.SiparisDetaylari sd ON sd.Detay_ID = i.Detay_ID;
END
GO