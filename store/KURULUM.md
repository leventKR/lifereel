# LifeReel — Kurulum: neyi nereye gireceksin

Kod tarafı hazır. RevenueCat, Firebase Analytics, Crashlytics, yasal linkler, puan isteme ve iOS/Android
derleme ayarlarının hepsi bağlı. Senin işin **panellerden 4 değeri ve 2 dosyayı alıp aşağıdaki yerlere koymak.**

## Özet: projede dokunacağın yerler

| # | Dosya | Ne koyacaksın | Nereden alacaksın |
|---|-------|---------------|-------------------|
| 1 | `env/app.json` → `REVENUECAT_IOS_KEY` | `appl_` ile başlayan anahtar | RevenueCat → Project settings → **API keys** → App Store uygulamasının *Public app-specific API key*'i |
| 2 | `env/app.json` → `REVENUECAT_ANDROID_KEY` | `goog_` ile başlayan anahtar | Aynı ekran, Play Store uygulaması (Android'e geçince) |
| 3 | `env/app.json` → `APP_STORE_ID` | Sadece rakam, örn. `6747123456` | App Store Connect → uygulaman → **App Information → Apple ID** |
| 4 | `env/app.json` → `LEGAL_BASE_URL` | Yasal sayfaların adresi (varsayılan `https://lifereel.turtek.com.tr`) | `store/site/` klasörünü yayınladığın adres |
| 5 | `ios/Runner/GoogleService-Info.plist` | Dosyanın kendisi | Firebase → iOS uygulaması ekle → indir |
| 6 | `android/app/google-services.json` | Dosyanın kendisi | Firebase → Android uygulaması ekle → indir |
| 7 | `android/key.properties` + keystore | Sadece Android yayını için | README → "Upload key" (yarın gerekmez) |
| 8 | `store/site/*.html` | Şirket unvanı, adres, e-posta, tarih | `store/site/README.md` |

`env/app.json`'daki anahtarlar **public** anahtarlardır, commit etmek güvenlidir. Firebase config dosyaları da gizli değildir.
Bir alan boş kalırsa uygulama yine derlenir ve açılır; o özellik kapalı kalır (ör. Firebase dosyası yoksa Analytics kapalı).

Kontrol için:
```bash
sh tool/ios.sh check        # Mac
```
```powershell
.\tool\android.ps1 check
```

---

## 1. App Store Connect (önce bu: ürünler olmadan RevenueCat boş döner)

1. **Business → Agreements:** "Paid Apps" sözleşmesini kabul et, **banka ve vergi** bilgilerini gir. Durum *Active* olmadan sandbox'ta bile ürünler yüklenmez.
2. **Bundle ID:** developer.apple.com → Certificates, IDs & Profiles → Identifiers → **+** → App IDs → `com.turtek.lifereel` (Explicit).
   (Xcode'da otomatik imzalama da oluşturur, ama App Store Connect'te uygulamayı açmak için önce burada olmalı.)
3. **Apps → + → New App:** Platform iOS · Ad `LifeReel: 1 Second a Day` · Birincil dil English (U.S.) · Bundle ID `com.turtek.lifereel` · SKU `lifereel-ios`.
   Oluşunca **App Information → Apple ID** rakamını `env/app.json` → `APP_STORE_ID`'ye yaz.
4. **Monetization → Subscriptions:** grup oluştur: `LifeReel Plus`.
   | Product ID | Süre | Not |
   |------------|------|-----|
   | `lifereel_plus_yearly` | 1 Year | **Introductory Offer → Free → 1 Week** (7 gün deneme), tüm ülkeler |
   | `lifereel_plus_monthly` | 1 Month | Deneme yok |
   Her birine fiyat, en az bir dil için *Display Name* + *Description* (metinler `app-store-listing.md` §7) ve **Review Screenshot** (paywall ekran görüntüsü) ekle.
   Durum **Ready to Submit** olmalı; *Missing Metadata* durumundaki ürün sandbox'ta görünmez.
5. **Monetization → In-App Purchases → +:** Non-Consumable `lifereel_plus_lifetime` (aynı şekilde fiyat, metin, ekran görüntüsü).
6. **Users and Access → Integrations → In-App Purchase → +:** bir **In-App Purchase Key** oluştur, `.p8` dosyasını indir (**bir kez indirilebilir**), *Key ID* ve sayfanın üstündeki *Issuer ID*'yi not al. RevenueCat'e bunlar girilecek.
7. **Users and Access → Sandbox → Test Accounts → +:** test için gerçek olmayan bir e-postayla sandbox kullanıcısı.

## 2. RevenueCat

1. **Create project:** `LifeReel`.
2. **Apps & providers → + App Store:** Bundle ID `com.turtek.lifereel` · **In-App Purchase Key**: `.p8` dosyası + Key ID + Issuer ID (1.6'dan).
   Aynı ekranda verilen **App Store Server Notifications URL**'ini kopyala → App Store Connect → uygulaman → **App Information → App Store Server Notifications** → Production ve Sandbox'a yapıştır (Version 2).
3. **Product catalog → Products:** App Store'dan 3 ürünü içe aktar (`lifereel_plus_yearly`, `lifereel_plus_monthly`, `lifereel_plus_lifetime`).
4. **Entitlements → +:** identifier **tam olarak `plus`** (kod bu adı arar). 3 ürünü de bağla.
5. **Offerings → +:** identifier `default`, **Make current**. Paketler:
   | Paket | Ürün |
   |-------|------|
   | Annual (`$rc_annual`) | `lifereel_plus_yearly` |
   | Monthly (`$rc_monthly`) | `lifereel_plus_monthly` |
   | Lifetime (`$rc_lifetime`) | `lifereel_plus_lifetime` (kurucu üye dönemi bitince paketi kaldırman yeterli, uygulama gizler) |
   İsteğe bağlı: offering **Metadata**'ya `{"paywall_placement": "split"}` (paywall yerleşimi A/B testi; `onboarding` veya `after_first_moment` yazarsan herkes onu görür).
6. **Project settings → API keys:** App Store uygulamasının public anahtarını (`appl_...`) `env/app.json` → `REVENUECAT_IOS_KEY`'e yapıştır.
7. **Integrations → Firebase / Google Analytics:** Firebase projesi hazır olunca aç (panelin istediği Firebase App ID ve GA4 *Measurement Protocol API secret* değerleri: Firebase → Project settings → Integrations → Google Analytics → Data streams → ilgili stream). Uygulama Firebase kimliğini RevenueCat'e zaten gönderiyor; bu adım deneme, yenileme ve iptal olaylarının Analytics'e düşmesini sağlar.
8. Android'e geçtiğinde: **+ Play Store** app, paket `com.turtek.lifereel`, Google Cloud servis hesabı JSON'u (RevenueCat'in Play rehberi), `goog_` anahtarını `REVENUECAT_ANDROID_KEY`'e yaz.

## 3. Firebase

1. console.firebase.google.com → **Create project** `lifereel` → **Google Analytics'i aç** (yeni GA hesabı veya mevcut).
2. **Add app → iOS:** Bundle ID `com.turtek.lifereel`, App Store ID (varsa) → **GoogleService-Info.plist**'i indir → `ios/Runner/GoogleService-Info.plist` olarak koy.
   Firebase'in "SDK ekle" ve "kod ekle" adımlarını **atla**; ikisi de projede hazır. Xcode'a sürükleyip eklemene de gerek yok, derleme sırasında otomatik paketlenir.
3. **Add app → Android:** paket `com.turtek.lifereel` → **google-services.json**'u indir → `android/app/google-services.json`. SHA-1 gerekmez.
4. **Crashlytics** sekmesi → *Enable Crashlytics*. İlk rapor release build'den gelince panel açılır. (Debug ve QA build'leri bilerek veri göndermez.)
5. **Analytics → Admin → Data settings → Data retention → 14 months** (gizlilik politikasındaki süreyle aynı).
6. iOS'ta reklam kimliği kullanılmıyor; Firebase'in ATT/IDFA önerilerini uygulama.

## 4. Mac'te yarın, sırasıyla

```bash
# Yeni bilgisayarda (main boş; çalışma bu dalda):
git clone -b fix/qa-persona-findings https://github.com/leventKR/lifereel.git
cd lifereel
# Zaten klonluysa: git checkout fix/qa-persona-findings && git pull
flutter pub get
# 1) env/app.json'u doldur, GoogleService-Info.plist'i ios/Runner/ içine koy
sh tool/ios.sh check                       # hepsi OK mi?
open ios/Runner.xcworkspace                # Runner → Signing & Capabilities → Team: şirket hesabı
#                                            (+ Capability → In-App Purchase, isteğe bağlı ama ekle)
sh tool/ios.sh run                         # iPhone'a kur ve çalıştır
```
Ardından `store/ios-test-checklist.md`'yi baştan sona uygula. Satın alma testi için iPhone'da
**Ayarlar → App Store → Sandbox Hesabı**'na 1.7'deki kullanıcıyla gir.

TestFlight'a göndermek için:
```bash
sh tool/ios.sh ipa
```
Sonra Xcode → Window → Organizer → arşiv → **Distribute App → App Store Connect**. Her yüklemede
`pubspec.yaml` → `version: 1.0.0+1` sonundaki sayıyı artır (`+2`, `+3`...).

## 5. Mağaza sayfası (App Store Connect)
Metinler, ekran görüntüsü planı ve video kuralları: `app-store-listing.md`.
App Privacy cevapları: `privacy-forms.md`. Privacy Policy URL ve Support URL: `LEGAL_BASE_URL` + `/privacy.html`, `/support.html`.

## Sorun giderme
| Belirti | Sebep |
|---------|-------|
| Paywall "mağaza bağlı değil" diyor | `REVENUECAT_IOS_KEY` boş veya uygulama `--dart-define-from-file` olmadan çalıştırıldı (`tool/ios.sh` kullan). |
| Paywall fiyatlarda "—" gösteriyor | RevenueCat'te *current* offering yok, ürünler *Missing Metadata* veya Paid Apps sözleşmesi aktif değil. |
| Satın alındı ama Plus açılmadı | Entitlement adı `plus` değil veya ürün entitlement'a bağlı değil. |
| Firebase'de veri yok | Debug build'de veri bilerek gönderilmez. TestFlight/release build'de Analytics'te 24 saate kadar gecikme olabilir; anlık görmek için **DebugView**. |
| Derleme: "Signing for Runner requires a development team" | Xcode → Signing & Capabilities → Team seç. |
