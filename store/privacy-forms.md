# Gizlilik formları — hazır cevaplar

Uygulamanın gerçekte topladığı veri (Firebase + RevenueCat eklendikten sonra):

| Kaynak | Veri | Amaç |
|--------|------|------|
| RevenueCat | Satın alma geçmişi, anonim app user ID | Aboneliği açmak, geri yüklemek, abonelik analitiği |
| Firebase Analytics | Uygulama içi olaylar, app instance ID, cihaz modeli, OS, dil, yaklaşık ülke (IP'den) | Analitik |
| Firebase Crashlytics | Çökme kayıtları, tanılama, Crashlytics kurulum UUID'si | Hata ayıklama (uygulama işlevi) |
| **Toplanmayan** | Fotoğraf/video içeriği, reklam kimliği (AD_ID izni kaldırıldı, IDFA yok), kesin konum, e-posta, ad, rehber | — |

Hesap olmadığı için veriler kimliğe bağlı değil. İzleme (tracking) yok, reklam yok, veri satışı yok.

> Medya izinleri (kamera, mikrofon, fotoğraflar) cihaz içinde kullanılır, veri **cihazdan çıkmadığı** için "toplanan veri" sayılmaz.

---

## Google Play → Data safety

**Genel sorular**
| Soru | Cevap |
|------|-------|
| Uygulamanız gerekli kullanıcı veri türlerinden herhangi birini topluyor veya paylaşıyor mu? | **Evet** |
| Toplanan tüm kullanıcı verileri aktarım sırasında şifreleniyor mu? | **Evet** (Firebase ve RevenueCat HTTPS kullanır) |
| Kullanıcıların verilerinin silinmesini isteyebilecekleri bir yol sunuyor musunuz? | **Evet** — gizlilik politikasındaki e-posta adresi. Hesap olmadığı için "hesap silme URL'si" gerekmez. |

**Veri türleri** (hepsi için: Toplanıyor ✔ · Paylaşılmıyor · Geçici olarak işlenmiyor · **Zorunlu**, kullanıcı kapatamaz)

| Kategori → Tür | Amaç |
|----------------|------|
| Finansal bilgiler → **Satın alma geçmişi** | Uygulama işlevi, Analiz |
| Uygulama etkinliği → **Uygulama etkileşimleri** | Analiz |
| Uygulama bilgileri ve performansı → **Kilitlenme günlükleri** | Uygulama işlevi |
| Uygulama bilgileri ve performansı → **Teşhis** | Uygulama işlevi |
| Cihaz veya diğer kimlikler → **Cihaz veya diğer kimlikler** | Uygulama işlevi, Analiz |

Not: Google'ın tanımına göre hizmet sağlayıcıya (Firebase, RevenueCat) sizin adınıza aktarım **"paylaşım" sayılmaz**. Bu yüzden "Paylaşılıyor" işaretlenmez.

İşaretlenmeyecekler: Konum, Kişisel bilgiler, Fotoğraflar ve videolar (cihazdan çıkmıyor), Ses, Dosyalar, Takvim, Kişiler, Web'de gezinme.

---

## App Store Connect → App Privacy

**Data collection:** "Yes, we collect data from this app"

| Veri türü | Kullanım amaçları | Kimliğe bağlı mı (Linked to user)? | Takip (Tracking)? |
|-----------|-------------------|------------------------------------|-------------------|
| Purchases → **Purchase History** | App Functionality, Analytics | No | No |
| Identifiers → **User ID** (RevenueCat anonim ID) | App Functionality | No | No |
| Identifiers → **Device ID** (Firebase app instance / Crashlytics UUID) | Analytics, App Functionality | No | No |
| Usage Data → **Product Interaction** | Analytics | No | No |
| Diagnostics → **Crash Data** | App Functionality | No | No |
| Diagnostics → **Performance Data** | App Functionality | No | No |
| Diagnostics → **Other Diagnostic Data** | App Functionality | No | No |

Sonuçta mağaza sayfasında **"Data Not Linked to You"** bölümü görünür, "Data Used to Track You" görünmez. ATT izin penceresi gerekmez.

Bu tablo `ios/Runner/PrivacyInfo.xcprivacy` ile aynıdır. Biri değişirse diğerini de güncelle. Archive sonrası **Generate Privacy Report** ile SDK manifest'leriyle birleşik raporu kontrol et.

---

## Yaş derecelendirmesi
- **Apple (yeni anket):** şiddet, cinsellik, kumar vb. hepsi "None". Kullanıcı içeriği: uygulama içinde paylaşım/sohbet yok. Beklenen sonuç **4+**.
- **Play (IARC):** kategori "Tüm diğer uygulama türleri"; kullanıcılar arası iletişim yok, konum paylaşımı yok, dijital ürün satın alma **var**. Beklenen sonuç **PEGI 3 / Herkes**.

## AB satıcı (DSA trader) beyanı
Her iki mağazada **"Trader"** seç. AB'de herkese açık görünecek bilgiler: şirket unvanı, adres, telefon, e-posta. Apple bunları doğrulama kodu ile kontrol eder.

## İhracat uyumluluğu (Apple)
`ITSAppUsesNonExemptEncryption = false` Info.plist'te var. Yalnızca HTTPS kullanıldığı için muaf; ek belge gerekmez.
