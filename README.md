### cosmetic-dagitim-satis-ve-stok-yonetimi-veritabani ###
MS SQL Server ile geliştirilmiş satış, stok ve depo yönetimi veritabanı projesi

# 01_schema_sql  Dosyası için: 
### Şema Yapısı
MüşteriID, ŞehirID, AdresID, KategoriID, MarkaID, ÜrünID, DepoID,Calisan_ID  gibi benzersiz olması gereken kısımları INT IDENTITY(1,1) ile birer birer artacak şekilde tanımladım

### ALIAS
İki farklı tabloyu birbirine bağlar iken örneğin; hem Şehirler tablosunda hem de Ülkeler tablosunda ÜlkeID sütunu bulunacağından; ÜlkeID gibi başka bir tablodaki PK bir diğeri, FK kullanarak iki tabloyu birbirine bağladım.Buna diğer örnekler (MusteriID, SehirID, UstKategori,KategoriID, MarkaID, Urün ID )

### PK,CK,FK Mantığı 
UlkeADi, MarkaADi gibi tekrarlanmasını tercih etmeyeceğimiz veriler için NVARCHAR(100) karakter sınırı koyarak UNIQUE_Ulkeler_Ad UNIQUE ile UNIQ değer olmasını sağladım. Boş bırakılan alan NULL gelmemesi için Default olarak MusteriTipi verisinin Bireysel seçilmesi için DF kullandım. 
Birim_Fiyat  alanının 0'dan büyük olmasını zorunlu tutmak için CK kullandım ve Birim_Fiyat'ı DECIMAL(18,2) olarak tanımladım.
 Siparis_Tarihi sistem DEFAULT olarak kendi otomatik eklemesi için DF, SYSDATETIME() kullandım
Uygulamanın sorgu performansını artırmak ve raporlama süreçlerini hızlandırmak amacıyla sorguda en çok filtrelenen, join yapılan sütunlara index vermeyi tercih ettim.


# 02_data_sql Dosyası için:
### ALIAS ve CHOOSE(), CASE , CAST() Yapıları 
INSERT INTO ile Ulkeler için verileri tanımladıktan sonra; Şehirler tablosu için geçici bir tablo oluşturarak Ulkeler tablosu ile eşleştirmek için ALIAS kullandım. Bundan sonraki tabloları bağlamak için yine aynı mantıkta ilerledim ve ALIAS kullandım.(Ana Kategori-Alt Kategori, Departman-Çalisan, Çalışan-Yonetici) 
Müşteri tablosunu manuel olarak değil test verileriyle doldurmak amacıyla SQL üzerinden toplu veri üretimi gerçekleştirdim.
Bu süreçte CHOOSE(), CASE, CAST() ve metin birleştirme fonksiyonları için çeşitli SQL kaynakları ve teknik dokümantasyonlardan yararlandım ve bu fonksiyonları kullanılarak rastgele müşteri adları, soyadları, firma bilgileri, e-posta adresleri ve telefon numaraları oluşturdum.
şehir bilgisi atarken şehirlerin dengeli şekilde dağıtılabilmesi amacıyla CTE  ve ROW_NUMBER() fonksiyonu kullandım
### CTE
CTE, sorgu içerisinde geçici bir sonuç kümesi oluşturduğundan bu projede şehir listesini daha kolay yönetmek ve sorgu okunabilirliğini artırmak amacıyla kullandım.
ROW_NUMBER() fonksiyonu, şehir kayıtlarına sıralı bir sıra numarası verir,Bu sıra numaraları sayesinde müşteriler şehirler arasında döngüsel şekilde dağıtıldı.
COUNT(*) OVER() ile sistemde bulunan toplam şehir sayısı hesaplandı. Böylece müşteri numarası üzerinden yapılan matematiksel işlemlerle hangi müşterinin hangi şehre atanacağı belirlendi. 
### CROSS JOIN
Tüm depo ve ürün kombinasyonlarını oluşturmak için CROSS JOIN kullandım. Bu sayede her depoda her ürün için stok kaydı oluşturabildim.
Sipariş durumlarına bağlı kargo durumlarını üretirken CROSS APPLY kullandım. Bu yapı sayesinde her sipariş için dinamik olarak ilgili kargo durumları  ve anlamlı veriler oluşmuş oldu.
Veri bütünlüğünü korumak amacıyla sipariş üretim süreçlerini Transaction içerisinde çalıştırdım. Herhangi bir hata durumunda işlemlerin geri alınabilmesi için BEGIN TRAN, COMMIT ve XACT_ABORT yapılarından yararlandım.
### Toplu Veri Üretimi
Sipariş, sipariş detayları, ödemeler, kargolar, stok hareketleri, iadeler ve fiyat geçmişi kayıtlarını otomatik olarak oluşturdum. Böylece sistemin;
gibi iş süreçlerini gerçekçi senaryolar üzerinden test edebilecek bir veri seti oluşturmayı amaçladım.
Bu bölümde kullanılan CTE,  CROSS APPLY,  ve veri üretim tekniklerinin bir kısmını Microsoft SQL Server dokümantasyonları, teknik bloglar ve çevrimiçi kaynaklar üzerinden araştırarak öğrendim.Bu yapıları proje ihtiyaçlarına göre uyarlayarak kullanmaya çalıştım.

# 03_sp_sql dosyası için: 

Sipariş oluşturma işlemlerini merkezi olarak yönetebilmek amacıyla  Stored Procedure geliştirdim.
Table-Valued Parameter
Birden fazla ürünü tek seferde siparişe ekleyebilmek için User Defined Table Type yapısını kullandım. Bu sayede ürün listesini prosedüre tablo olarak gönderebildim.
#### Transaction Yönetimi
Sipariş oluşturma, stok düşme ve stok hareketi oluşturma işlemlerinin tamamını Transaction içerisinde çalıştırdım. Herhangi bir hata oluştuğunda tüm işlemlerin geri alınmasını sağladım.
#### TRY-CATCH Yapısı
Olası hata senaryolarını yönetebilmek için TRY-CATCH kullandım. Hata durumunda Rollback gerçekleştirip hatayı çağıran uygulamaya geri ilettim.
#### Veri Doğrulama Kontrolleri
Sipariş oluşturulmadan önce;kontrol ettim.Sipariş onaylanmadan önce depodaki mevcut stok miktarını  kontrol ettim. Yetersiz stok durumunda kullanıcıya detaylı hata mesajı döndürdüm.
Aynı ürün için aynı anda birden fazla sipariş oluşturulması durumunda hatalı stok düşüşlerini önlemek amacıyla kilitleme mekanizması(UPDLOCK / HOLDLOCK) kullandım. Bu yapıyı araştırarak öğrendim ve eş zamanlı veri tutarlılığını korumak amacıyla uyguladım.
#### Sipariş Detaylarının Oluşturulması
Sipariş kaydı oluşturulduktan sonra ürünler sipariş detaylarına aktarılmakta, güncel ürün fiyatları kullanılarak sipariş tutarı hesaplanmaktadır.
#### Stok Hareketleri
Sipariş tamamlandığında ilgili depodaki stok miktarını azaltıp ayrıca stok hareket kayıtları oluşturdum. Böylece stok giriş ve çıkışlarının geçmişini takip edilebilir hale getirdim.
Araştırma ve Öğrenme Süreci
Transaction yönetimi, kilitleme mekanizmaları (UPDLOCK, HOLDLOCK) konularında  çeşitli teknik kaynaklardan yararlanarak araştırma yaptım ve öğrendiklerimi proje içerisinde uygulamaya çalıştım.

# 04_triggers_sql dosyası için:
Bazı işlemlerin otomatik gerçekleşmesi için  Trigger yapıları kullandım. Trigger'ları kullanmayı ve iş mantığına uygun şekilde tasarlamayı araştırarak öğrendim.
Ürün fiyatı güncellendiğinde geçmiş fiyat bilgisinin kaybolmaması için bir trigger oluşturdum.

Bu trigger sayesinde:

Ürünlerin fiyat geçmişini takip edebilecek bir yapı oluşturdum.
İade kaydı oluşturulduğunda bazı işlemlerin otomatik yapılması için ikinci bir trigger geliştirdim.

Bu sayede iade işlemleri sırasında manuel stok güncelleme ihtiyacı azaltılmış oldu.
inserted ve deleted Tabloları

Trigger içerisinde SQL Server'ın sağladığı inserted ve deleted sanal tablolarını kullandım.

Bu yapıları özellikle fiyat değişikliklerini tespit etmek için kullandım.
#### Araştırma ve Öğrenme Süreci
Bu bölümde Trigger yapıları, inserted/deleted tabloları,hakkında  çeşitli teknik kaynaklardan yararlanarak araştırma yaptım. Öğrendiğim yapıları proje ihtiyaçlarına göre uyarlayarak kullanmaya çalıştım.


# 05_query.sql dosyası için:
### Satış Analizi ve Yönetim Raporu
Projenin raporlama tarafını geliştirmek amacıyla son 12 aylık satış performansını analiz eden kapsamlı bir sorgu oluşturdum.
Bu sorguda kategori, şehir, müşteri, sipariş, ödeme, kargo ve iade verilerini bir araya getirerek yönetimsel kararları destekleyebilecek özet bilgiler üretmeyi amaçladım.
#### Recursive CTE (Özyinelemeli CTE)
Kategori yapısı alt kategori ve üst kategori ilişkisine sahip olduğu için Recursive CTE kullandım.
Bu yapı sayesinde:
- Alt kategorileri üst kategorilere bağlayabildim.
- Kategori ağacını tek sorguda oluşturabildim.
- Ana kategori bazında raporlama yapabildim.
Bu yapıyı araştırarak öğrendim ve proje içerisinde uyguladım.

#### Çoklu CTE Kullanımı
Sorguyu daha okunabilir ve yönetilebilir hale getirmek için işlemleri parçalara ayırarak birden fazla CTE kullandım.
Her CTE farklı bir iş yaptı:
- Kategori ağacı oluşturma
- Son 12 aylık dönem hesaplama
- Satış verilerini hazırlama
- Sipariş durumlarını belirleme
- Aylık özet üretme
- En çok satan ürünleri bulma

#### Window Fonksiyonları

`ROW_NUMBER()` ve `LAG()` fonksiyonlarını kullandım.

- `ROW_NUMBER()` ile en çok satan ürünleri sıraladım.
- `LAG()` ile önceki ayın verisini alarak aylık ciro değişim oranlarını hesapladım. Bu fonksiyonu araştırarak öğrendim
#### İade ve Net Ciro Hesaplamaları

İade edilen ürünleri satışlardan düşerek Net Ciro hesaplaması yaptım. Bu hesaplama için teknik kaynaklardan yaralandım
Böylece yalnızca satış miktarını değil, gerçek gelir performansını da analiz edebildim.

#### KPI ve Performans Göstergeleri

Rapor içerisinde aşağıdaki göstergeleri ürettim:

- Brüt Ciro
- Net Ciro
- Tekil Müşteri Sayısı
- Sipariş Sayısı
- Ortalama Sepet Tutarı
- Aylık Ciro Değişim Oranı
- Ödemesi Tamamlanmamış Siparişler
- Kargoya Verilmemiş Siparişler
- Kategori Bazında En Çok Satan Ürün

#### Araştırma ve Öğrenme Süreci

Bu sorgu geliştirilirken Recursive CTE, Window Functions (ROW_NUMBER, LAG), toplulaştırma işlemleri, hakkında çeşitli teknik kaynaklardan yararlanarak araştırma yaptım. Sonrasında öğrendiğim yapıları proje ihtiyaçlarına uygun şekilde uyarlamaya çalıştım.

