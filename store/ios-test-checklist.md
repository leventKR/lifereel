# LifeReel — iPhone ilk test listesi

> iOS tarafı şimdiye kadar hiç derlenmedi ve cihazda denenmedi. Kod Android'in birebir karşılığı olarak yazıldı,
> ama Swift tarafı (RenderEngine.swift) ilk derlemede küçük hatalar verebilir. Bu liste o yüzden **derlemeden** başlıyor.

## 0. Mac'te hazırlık (bir kez)
1. Repo'yu Mac'e çek, `flutter pub get`.
2. `open ios/Runner.xcworkspace` → Runner target → **Signing & Capabilities**:
   - Team: şirket hesabı. Bundle ID `com.turtek.lifereel` (App Store Connect'te kayıtlı olmalı).
   - **+ Capability → In-App Purchase** ekle (satın alma için gerekli).
3. Bağımlılıklar Swift Package Manager ile gelir (Podfile yok). Xcode ilk açılışta paketleri indirir.
4. iPhone'u kabloyla bağla. Telefonda **Ayarlar → Gizlilik ve Güvenlik → Geliştirici Modu**'nu aç.
5. İlk çalıştırma:
   ```bash
   flutter run -d <iphone> --dart-define=REVENUECAT_IOS_KEY=appl_xxx
   ```
   Derleme hatası olursa hatayı olduğu gibi gönder; Swift tarafı ilk kez derleniyor.

## 1. Açılış ve izinler
| # | Adım | Beklenen |
|---|------|----------|
| 1.1 | Uygulamayı ilk kez aç | Tanıtım ekranları açılır, çökme yok. Telefon Türkçe ise metinler Türkçe. |
| 1.2 | Tanıtım sonunda (veya ilk andan sonra) paywall | Fiyatlar görünür (RevenueCat anahtarı verildiyse), altta **Kullanım Koşulları · Gizlilik Politikası** linkleri açılır. |
| 1.3 | Galeriden video seç | **İzin sorulmaz** (iOS fotoğraf seçici izin istemez). Seçici açılır. |
| 1.4 | Kamerayla video çek | İlk seferde **kamera** ve **mikrofon** izni sorulur, metinler Türkçe/İngilizce doğru. |
| 1.5 | Kamera iznini reddet, sonra tekrar dene | Uygulama çökmez; anlaşılır bir hata görünür. |
| 1.6 | Ayarlar → Hatırlatıcıyı aç | **Bildirim izni** sorulur. İzin verilirse seçilen saatte bildirim gelir (uygulama kapalıyken dene). |

## 2. An ekleme (normalize)
Her biri için: kayıt birkaç saniyede biter, takvimde küçük resim görünür, anı açınca 1 sn'lik klip doğru yönde oynar.

| # | Kaynak | Özellikle bak |
|---|--------|---------------|
| 2.1 | Dikey iPhone videosu | Yön doğru, tarih etiketi sol üstte. |
| 2.2 | **HDR video** (iPhone 12+ varsayılan kayıt: Ayarlar → Kamera → Video Kaydet → HDR Video açık) | ⚠️ **En riskli madde.** Renkler soluk/aşırı parlak mı? Sonuç kötüyse haber ver: okuma tarafına SDR dönüşümü eklenecek. |
| 2.3 | Yatay video | Kırpılıp dikey kareye oturur, siyah bant yok. |
| 2.4 | Ön kamera (selfie) videosu | Ayna/yön doğru. |
| 2.5 | Ağır çekim (slo-mo) video | Klip oluşur, kare takılması yok. |
| 2.6 | iCloud'da duran (telefonda olmayan) video | Seçicide indirilir; bu sırada yükleniyor göstergesi kalır, sonra devam eder. |
| 2.7 | 1 foto, 5 foto (HEIC dahil) | Kayan geçiş, fotoğraflar dik (EXIF yönü doğru). |
| 2.8 | Sessiz video / sesi olan video | Klipte ses varsa duyulur; sessizde hata yok. |

## 3. Film oluşturma
| # | Adım | Beklenen |
|---|------|----------|
| 3.1 | Ücretsiz kullanıcı: aylık film, hazır müzik | Film oluşur, müzik var, sağ altta **LifeReel** filigranı. |
| 3.2 | Plus: kendi müziğini seç (Dosyalar'dan mp3/m4a) | Seçici açılır, önizleme çalar, film seçilen bölümden başlayan müzikle oluşur. |
| 3.3 | Plus: müziksiz film | Klip sesleri duyulur, filigran yok. |
| 3.4 | Film oluşurken ekranı bekle (dokunma) | **Ekran kilitlenmez** (oluşturma süresince otomatik kilit kapatıldı). |
| 3.5 | Film oluşurken uygulamadan çık, 1 dk sonra dön | Ya biter ya da "oluşturulamadı" + **Tekrar dene** görünür. Çökme yok. (iOS arka planda uzun video işini durdurur; bu beklenen davranış.) |
| 3.6 | Uygulamayı kapatıp aç, aynı ayın filmine git | Son oluşturulan film oynar. **Plus + müzikli filmde müzik duyulmalı** (bu senaryo için düzeltme yapıldı). |
| 3.7 | Yıllık film (Plus) | 12 ay birleşir; uzun sürebilir, uygulamayı açık tut. |
| 3.8 | Hata mesajları | Telefon İngilizce iken hata/ilerleme metinleri İngilizce (önceden iOS'ta Türkçe sabit metin görünüyordu, düzeltildi). |

## 4. Oynatma ve ses
| # | Adım | Beklenen |
|---|------|----------|
| 4.1 | Telefon **sessiz modda** iken filmi oynat | Ses yine duyulur. |
| 4.2 | Arka planda Spotify/Müzik çalarken film aç | Diğer müzik durur, film sesi çalar. |
| 4.3 | Filmi yan çevir | Tam ekran yatay oynar; çıkınca uygulama dikeye döner. |
| 4.4 | AirPods/bluetooth kulaklık | Ses kulaklıktan gelir. |

## 5. Paylaşma ve kaydetme
| # | Adım | Beklenen |
|---|------|----------|
| 5.1 | Film → Paylaş → **Videoyu Kaydet** | İlk seferde "Fotoğraflara ekle" izni sorulur; video Fotoğraflar'a düşer. |
| 5.2 | Paylaş → WhatsApp / Instagram | Video gider, ses ve filigran doğru. |

## 6. Satın alma (Sandbox)
Önkoşul: App Store Connect'te ürünler + Paid Apps Agreement, RevenueCat iOS uygulaması, Xcode'da In-App Purchase capability.
1. iPhone: **Ayarlar → App Store → Sandbox Hesabı** ile bir sandbox test kullanıcısına giriş yap.
2. Paywall → yıllık → "7 günlük ücretsiz denemeyi başlat" → sandbox onayı → Plus açılır, paywall kapanır.
3. Uygulamayı sil, yeniden kur → Ayarlar → LifeReel Plus → **Satın almayı geri yükle** → Plus geri gelir.
4. Ayarlar → **Aboneliği yönet** → App Store abonelik ekranı açılır.
   Sandbox'ta yıllık abonelik yaklaşık 1 saatte, deneme birkaç dakikada yenilenir; bu normal.

## 7. Diğer
- Ayarlar → Gizlilik/Koşullar/Destek linkleri Safari'de açılır (site yayınlanmadıysa 404 normal).
- "LifeReel'i puanla" iOS'ta yalnızca `--dart-define=APP_STORE_ID=...` verilince görünür.
- İlk aylık filmi sonuna kadar izleyip kapatınca puan penceresi çıkabilir (geliştirme build'inde her zaman, TestFlight'ta hiç çıkmaz; bu Apple'ın kuralı).
- Bilinen eksik: **uygulama ikonu ve açılış ekranı hâlâ Flutter varsayılanı.**

## Sorun bildirirken
Xcode → Window → Devices and Simulators → telefonun → **Open Console**, `LifeReel` diye filtrele. Render hataları `[LifeReel] ... failed:` satırıyla düşer; o satırı gönder.
