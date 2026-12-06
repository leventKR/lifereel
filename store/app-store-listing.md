# LifeReel — App Store Listeleme Paketi

> Hazırlanma: 2026-12-05 · Bundle ID: `com.turtek.lifereel` · iOS 15+ · iPhone + iPad
> Diller: İngilizce (birincil) + Türkçe. Karakter sınırları parantez içinde.

---

## 0. Yüklemeden önce düzeltilmesi gerekenler (ret riski)

| # | Sorun | Neden önemli | Ne yapılmalı |
|---|-------|--------------|--------------|
| 1 | ✅ **Çözüldü:** Paywall'a ve Ayarlar'a Kullanım Koşulları + Gizlilik Politikası linkleri eklendi. ~~Paywall'da Gizlilik Politikası ve Kullanım Koşulları (EULA) linki yok~~ | Yönerge 3.1.2: otomatik yenilenen abonelikte bu linkler satın alma ekranında olmak zorunda. En sık ret sebebi. | Paywall'ın altına "Terms of Use · Privacy Policy · Restore" satırı ekle. Apple'ın standart EULA'sını kullanabilirsin: `https://www.apple.com/legal/internet-services/itunes/dev/stdeula/` |
| 2 | **Hazır preview videoları 30,07 sn** | Uygulama önizleme videosu en fazla **30 sn** olabilir. 30,07 sn reddedilir. | 29,5 sn'ye kırp (komut aşağıda). |
| 3 | **Videolar 1080×1920** | 6,9"/6,5" iPhone için önizleme çözünürlüğü **886×1920**. 1080×1920 yalnızca eski 5,5" boyutu için kabul edilir. | 886×1920 olarak dışa aktar. |
| 4 | **UGC/stok videolar App Store önizlemesine uygun değil** | Apple önizlemede **uygulamanın içinden yakalanmış görüntü** ister. Konuşan kafa, stok klip ya da telefon tutan el reddedilir. | `organic`, `baby-first-year`, `dog` videoları TikTok/Instagram/Meta reklamı için kalsın. App Store için gerçek ekran kaydıyla yeni bir video yap (Bölüm 6). |
| 5 | ✅ **Çözüldü:** ilk sürüm yalnızca iPhone (`TARGETED_DEVICE_FAMILY = 1`). ~~iPad destekleniyor~~ | iPad açıksa 13" iPad ekran görüntüleri **zorunlu**. Ayrıca inceleme ekibi uygulamayı iPad'de de dener. | iPad arayüzü hazır değilse ilk sürümde yalnızca iPhone yap (`TARGETED_DEVICE_FAMILY = 1`). Hazırsa 13" iPad görüntüleri de çek. |
| 6 | ✅ **Metin hazır:** `store/site/` (EN+TR). Yer tutucuları doldurup yayınla. ~~Gizlilik Politikası URL'si~~ | App Store Connect'te zorunlu alan. | Basit bir sayfa yayınla: "Fotoğraflar cihazda kalır, hesap yok; satın alma işlemleri RevenueCat ve Apple üzerinden yürür." |
| 7 | ✅ **Çözüldü:** `ios/Runner/PrivacyInfo.xcprivacy` eklendi. ~~Privacy Manifest yok~~ | Uygulamanın kendi Swift kodu (RenderEngine) dosya zaman damgası gibi gerekçe gerektiren API'leri kullanıyorsa manifest istenir. | Xcode'da Runner'a `PrivacyInfo.xcprivacy` ekle. Archive sonrası çıkan "Privacy Report" ile kontrol et. |

Videoyu 29,5 sn ve 886×1920 yapmak için (ortadan kırpar, önemli içerik ortadaysa kullan):

```powershell
ffmpeg -i promo-video/out/lifereel-appstore-preview-30fps.mp4 -t 29.5 -vf "crop=886:1920,fps=30" -c:v libx264 -profile:v high -pix_fmt yuv420p -b:v 10M -c:a aac -b:a 256k -ar 48000 -ac 2 promo-video/out/appstore-preview-886x1920.mp4
```

---

## 1. İsim ve alt başlık

Apple aramada **başlık + alt başlık + anahtar kelimeleri** birlikte indeksler. Aynı kelimeyi iki alanda tekrar etmek boşa yer harcar.

### İngilizce (birincil)
- **App Name (30):** `LifeReel: Daily Video Diary` → 27 karakter (App Store Connect'te kayıtlı; "LifeReel" tek başına başkasında)
- **Subtitle (30):** `1 Second a Day, Film a Month` → 28 karakter

Neden: "1 second a day", "video diary", "daily video" ve "memories" bu kategorinin en çok aranan ifadeleri. Rakamlı "1" kullanmak "1 second" aramasını doğrudan yakalar. "1 Second Everyday" bir rakibin marka adı, o yüzden **"Everyday" kelimesini kullanmıyoruz**. "1 Second a Day" ise genel, tanımlayıcı bir ifade.

Alternatif alt başlıklar:
- `Turn Each Month Into a Film` (27)
- `Video Journal & Monthly Movie` (29)

### Türkçe
- **Uygulama Adı (30):** `LifeReel: Günde 1 Saniye` → 24 karakter
- **Alt Başlık (30):** `Video Günlüğü ve Anı Filmi` → 26 karakter

---

## 2. Anahtar kelimeler (100 karakter, virgülle ayrılır, boşluk bırakılmaz)

Kurallar: başlıkta ve alt başlıkta geçen kelimeleri tekrar etme, tekil yaz, rakip marka adı kullanma.

**EN (99):**
```
journal,vlog,montage,clip,recap,highlight,baby,kids,family,pet,photo,calendar,yearly,movie,memories
```

**TR (99):**
```
günlük,vlog,montaj,klip,bebek,çocuk,aile,köpek,kedi,fotoğraf,takvim,yıllık,özet,hatıra,kolaj,anılar
```

Not: Türkçede Apple ekleri iyi ayıramaz. Bu yüzden alt başlıkta "Günlüğü" geçse de "günlük" ayrıca yazıldı.

---

## 3. Promotional Text (170) — sürüm göndermeden istediğin zaman değiştirilebilir

**EN:**
> Your year, one second at a time. Add a moment each day and LifeReel turns your month into a film automatically. No account, nothing uploaded.

**TR:**
> Yılın, saniye saniye. Her gün bir an ekle, LifeReel ay sonunda filmini kendiliğinden hazırlasın. Hesap yok, hiçbir şey yüklenmez.

İpucu: Yılbaşı, Anneler Günü gibi dönemlerde bu alanı değiştir. Örnek: "Start today, and on Dec 31 you'll have your 2027 film."

---

## 4. Description (4000)

İlk 3 satır "daha fazla" butonundan önce görünür; en vurucu cümleler orada olmalı. Açıklama metni aramada indekslenmez ama kullanıcının indirme kararını etkiler.

### EN

```
One second every day. One film every month.

You take hundreds of photos and videos and never watch them again. LifeReel picks one second from each day and, at the end of the month, turns them into a short film you'll actually rewatch.

HOW IT WORKS
• Add a moment: pick a video and slide the 1-second window, or add 1–5 photos.
• Watch your calendar fill up, day by day, with a streak to keep you going.
• At the end of the month your film is ready. Missing days are skipped, with no black frames.
• Add music, watch it full screen and share it anywhere.

MADE FOR THE MOMENTS THAT MATTER
• Your baby's first year, from tiny hands to first steps
• Your dog growing up
• A year of travel, school, fitness or a new city
• Everyday life with your partner, kids or friends

Keep separate stories in separate channels: Family, Baby, Travel, Pet.

PRIVATE BY DESIGN
No account. No cloud. Your photos, videos and films stay on your phone, and every film is rendered on your device.

GENTLE DAILY REMINDER
One reminder a day, at a time you choose. It's skipped on days you've already added a moment.

FREE
• 1 channel
• 1 moment per day
• 3 soundtracks
• Monthly film (with watermark)
• Sharing

LIFEREEL PLUS
• Clean films without watermark
• Use your own music
• Annual film: your 12 months in one movie
• 30-second highlight films and longer moments
• Multiple channels

Try the yearly plan free for 7 days.

SUBSCRIPTION DETAILS
LifeReel Plus is available as a monthly or yearly auto-renewing subscription. Payment is charged to your Apple ID at confirmation of purchase. The subscription renews automatically unless it is cancelled at least 24 hours before the end of the current period. Your account is charged for renewal within 24 hours before the end of the current period. You can manage or cancel your subscription in your App Store account settings. Any unused part of a free trial is forfeited when you purchase a subscription.

Terms of Use: https://lifereel.turtek.com.tr/terms.html
Privacy Policy: https://lifereel.turtek.com.tr/privacy.html

Start today. In a year, you'll have your whole year on film.
```

### TR

```
Her gün bir saniye. Her ay bir film.

Yüzlerce fotoğraf ve video çekiyoruz ama bir daha hiç bakmıyoruz. LifeReel her günden bir saniye alır ve ay sonunda bunları, tekrar tekrar izleyeceğin kısa bir filme dönüştürür.

NASIL ÇALIŞIR
• Günün anını ekle: videodan 1 saniyelik pencereyi kaydırarak seç ya da 1–5 fotoğraf ekle.
• Takvimin gün gün dolsun, seri sayacı seni motive etsin.
• Ay bitince filmin hazır. Boş günler atlanır, siyah kare olmaz.
• Müzik ekle, tam ekran izle, istediğin yerde paylaş.

ÖNEMLİ ANLAR İÇİN
• Bebeğinin ilk yılı: minik ellerden ilk adımlara
• Köpeğinin büyüyüşü
• Seyahatlerle, okulla, sporla ya da yeni bir şehirde geçen bir yıl
• Eşinle, çocuklarınla, arkadaşlarınla sıradan günler

Her hikâye ayrı bir kanalda: Aile, Bebek, Seyahat, Köpeğim.

GİZLİLİK ÖNCELİKLİ
Hesap yok. Bulut yok. Fotoğrafların, videoların ve filmlerin telefonunda kalır. Her film cihazında oluşturulur.

NAZİK GÜNLÜK HATIRLATICI
Seçtiğin saatte günde tek bir hatırlatma. O gün an eklediysen gönderilmez.

ÜCRETSİZ
• 1 kanal
• Günde 1 an
• 3 müzik
• Aylık film (filigranlı)
• Paylaşım

LIFEREEL PLUS
• Filigransız, temiz filmler
• Kendi müziğini kullan
• Yıllık film: 12 ayın tek bir filmde
• 30 saniyelik özet filmler ve daha uzun anlar
• Birden fazla kanal

Yıllık planı 7 gün ücretsiz dene.

ABONELİK BİLGİLERİ
LifeReel Plus aylık veya yıllık, otomatik yenilenen bir aboneliktir. Ödeme, satın alma onaylandığında Apple Kimliğinden alınır. Abonelik, mevcut dönemin bitiminden en az 24 saat önce iptal edilmezse otomatik olarak yenilenir. Yenileme ücreti dönem bitmeden önceki 24 saat içinde tahsil edilir. Aboneliğini App Store hesap ayarlarından yönetebilir veya iptal edebilirsin. Abonelik satın alındığında ücretsiz denemenin kalan kısmı geçersiz olur.

Kullanım Koşulları: https://lifereel.turtek.com.tr/tr/terms.html
Gizlilik Politikası: https://lifereel.turtek.com.tr/tr/privacy.html

Bugün başla. Bir yıl sonra bütün yılın bir filmde olsun.
```

---

## 5. Ekran görüntüleri

> **Hazır set (EN, 4 adet, 1320×2868):** `store/screenshots/ios/` — oynatıcı, takvim, MicroScrubber, "film hazır" + müzik kartı.
> Yeniden üretmek için: `flutter test tool/store_screenshots/store_screenshots_test.dart --dart-define=SHOT_IMAGES=<jpg klasörü> --dart-define=SHOT_OUT=<ham klasör>`, ardından `python tool/store_screenshots/compose.py <ham klasör> store/screenshots/ios ios`.

### Teknik
- **iPhone 6,9" (zorunlu):** 1320×2868 veya 1290×2796, PNG/JPG, dikey. Apple bu boyutu küçük ekranlar için otomatik ölçekler.
- **iPad 13" (iPad açıksa zorunlu):** 2064×2752 veya 2048×2732.
- En fazla 10 görüntü. **İlk 3 görüntü arama sonuçlarında görünür**, indirme kararının büyük kısmı burada verilir.
- Her dil için ayrı set hazırla (EN + TR).

### Görsel dil
- Üst 1/3'te **kısa ve kalın başlık** (en fazla 5–6 kelime). Altında gerçek uygulama ekranı: ince çerçeveli iPhone ya da çerçevesiz, köşeleri yuvarlatılmış.
- Arka plan: uygulamanın koyu temasıyla uyumlu derin lacivert veya siyah, üzerinde sıcak tonlu (gün batımı turuncusu/altın) vurgu rengi. Tüm görüntülerde aynı palet.
- İçerik **duygusal ve gerçek** olmalı: bebek eli, koşan köpek, sahil, doğum günü pastası, yürüyüş. Takvim hücrelerinde 25–30 dolu gün görünsün; boş takvim gösterme.
- Kişilerin yüzü görünüyorsa **izinli veya lisanslı** görsel kullan (kendi çekimlerin ya da ticari lisanslı stok).
- 1–3. görüntüler yan yana **tek bir panorama** gibi akabilir: takvim → film şeridi → oynayan film.

### Sıralama ve metinler

| # | Ekran | EN başlık | TR başlık |
|---|-------|-----------|-----------|
| 1 | **Oynatıcıda tam ekran film**: sıcak bir an (bebek ve anne veya köpek), altta ilerleme çubuğu, "October film" etiketi | **One second a day. A film every month.** | **Günde 1 saniye. Her ay bir film.** |
| 2 | **Takvim ızgarası**: 28/31 gün dolu, küçük resimler, "12-day streak" rozeti | **Your month, one day at a time** | **Ayın, gün gün dolsun** |
| 3 | **MicroScrubber**: videonun üstünde 1 saniyelik pencere ve parmak ikonu | **Slide. Pick your second. Save.** | **Kaydır. Saniyeni seç. Kaydet.** |
| 4 | **"Film hazır" ekranı**: poster ve "Watch film" butonu, yanında küçük "3 days skipped · no black frames" notu | **Your film makes itself** | **Filmin kendiliğinden hazır** |
| 5 | **Yıllık film**: 12 ay posteri ızgarası | **12 months. One movie.** | **12 ay. Tek film.** |
| 6 | **Kanallar**: Family / Baby / Max (köpek) avatarlarıyla | **A channel for every story** | **Her hikâyeye bir kanal** |
| 7 | **Müzik seçimi**: dalga formu ve seçili bölüm | **Add music. Feel the movie.** | **Müziği ekle, filmi hisset** |
| 8 | **Gizlilik**: kilit ikonu ve "Stored only on this device" metni | **No account. No cloud. Just yours.** | **Hesap yok. Bulut yok. Sadece senin.** |
| 9 (ops.) | **Hatırlatıcı bildirimi**: kilit ekranında "One second from today?" | **A gentle nudge, once a day** | **Günde bir nazik hatırlatma** |

---

## 6. App Preview videosu

> **Hazır dosya:** `promo-video/out/lifereel-appstore-preview-886x1920.mp4` (29,5 sn, 886×1920, 30 fps). `LifeReelAppStorePreview` kompozisyonundan üretilir: kapanıştaki deneme/fiyat satırı ve App Store/Google Play rozetleri gizlidir. Rozetli `LifeReelPromo` yalnızca sosyal medya reklamı içindir.

### Teknik
- **15–30 sn** (hedef 27–29 sn), **886×1920**, 30 fps, H.264, AAC stereo, en fazla 500 MB.
- Ekran görüntülerinden önce gösterilir ve **sessiz olarak otomatik oynar**. Mesaj sese değil **yazıya** dayanmalı.
- Görüntünün çoğu **gerçek ekran kaydı** olmalı (iPhone'da Denetim Merkezi → Ekran Kaydı). Üstüne başlık ve geçiş eklenebilir. Uygulamanın ürettiği film de uygulama içeriği sayılır, gösterilebilir.
- Fiyat, "indir" çağrısı, başka platform (Android vb.) gösterme.
- **Poster frame** (videonun kapak karesi) olarak ekran görüntüsü 1 ile aynı duygusal kareyi seç. Video oynamazsa kullanıcı bu kareyi görür.

### Senaryo (≈29 sn)

| Süre | Görüntü (ekran kaydı) | Ekrandaki yazı (EN / TR) |
|------|----------------------|--------------------------|
| 0–3 | **Sonuçla aç**: oynatıcıda aylık filmden hızlı, duygusal 6–8 saniyelik kesit (bebek, köpek, gün batımı) | *Your month, in one film.* / *Ayın, tek bir filmde.* |
| 3–8 | Galeriden video seç, 1 saniyelik pencereyi parmakla kaydır, "Save This Moment" | *Pick one second a day* / *Her gün bir saniye seç* |
| 8–13 | Takvim hızlandırılmış dolar (gün gün küçük resimler belirir), seri sayacı artar | *Watch your month fill up* / *Ayın gün gün dolsun* |
| 13–17 | Film oluşturma: Özet → Müzik → Oluştur, ilerleme | *At month's end, it's ready* / *Ay sonunda hazır* |
| 17–23 | **Duygusal zirve**: film tam ekran oynar, müzik yükselir | — (yazı yok, film konuşsun) |
| 23–26 | Hızlı kesitler: yıllık film ızgarası, kanallar | *Annual film · Channels* / *Yıllık film · Kanallar* |
| 26–29 | Logo + "LifeReel" + kilit ikonu | *Private. On your phone.* / *Gizli. Telefonunda.* |

Müzik: uygulamadaki "Golden Hour" veya "Memories" parçası, film zirvesinde (17–23) crescendo.

Mevcut materyal: `promo-video/src/scenes` (Hook, Calendar, Scrubber, FilmRender, Finale) bu akışla zaten örtüşüyor. Sahnelerdeki uygulama arayüzü yeniden çizilmişse, onları gerçek ekran kaydıyla değiştirmek ret riskini ortadan kaldırır.

Dil başına ayrı video: EN ve TR için yazılar farklı, görüntü aynı.

---

## 7. Diğer App Store Connect alanları

| Alan | Değer |
|------|-------|
| Birincil kategori | **Photo & Video** |
| İkincil kategori | **Lifestyle** |
| Yaş derecelendirmesi | **4+** (kullanıcı içeriği yalnızca cihazda kalıyor, paylaşım sistem paylaşım menüsüyle yapılıyor) |
| Fiyat | Ücretsiz + uygulama içi abonelik (Plus Aylık, Plus Yıllık, yıllıkta 7 gün deneme) |
| Abonelik grubu adı | `LifeReel Plus` |
| Abonelik görünen adı / açıklama | EN: "Plus Yearly" / "Clean films, your music, annual film." · TR: "Plus Yıllık" / "Filigransız film, kendi müziğin, yıllık film." |
| Copyright | `© 2026 [Şirket unvanı]` |
| Support URL | `https://lifereel.turtek.com.tr/support.html` |
| Marketing URL | Opsiyonel: landing page |
| Privacy Policy URL | `https://lifereel.turtek.com.tr/privacy.html` |
| Export compliance | `ITSAppUsesNonExemptEncryption` zaten Info.plist'te var |

### App Privacy (beslenme etiketi)
Firebase Analytics + Crashlytics ve RevenueCat eklendiği için **"Data Not Collected" seçme.** Hazır tablo: `store/privacy-forms.md`. Özet: Purchase History, User ID, Device ID, Product Interaction, Crash/Performance/Other Diagnostic Data; hepsi **kimliğe bağlı değil**, **takip yok**.

### App Review notları (İngilizce yaz)
```
LifeReel has no account or login. All media stays on the device and films are rendered on-device with AVFoundation.

To test:
1) Tap "Add a second to today", pick a video from the photo library, slide the 1-second window and save.
2) Open the month menu and tap "Monthly film" to create a film. Please keep the app in the foreground while the film renders (about 10–30 seconds).
3) LifeReel Plus (monthly or yearly; the yearly plan has a 7-day free trial) unlocks watermark-free films, custom music, annual film and multiple channels. The paywall is in Settings > Upgrade to LifeReel Plus.

Camera, microphone and photo library permissions are only requested when the user adds a moment.
```
İnceleme cihazında hiç medya olmayabilir. Bu notu ekle ya da test için örnek bir video ekini (App Review Attachment) yükle.

---

## 8. SEO / ASO özeti

1. **En değerli alan başlık**, sonra alt başlık, sonra anahtar kelimeler. Açıklama arama sonucunu etkilemez.
2. Kelimeyi **tekrar etme**; çoğul yazma; boşluk bırakma.
3. **Puan ve yorum** sıralamayı ciddi şekilde etkiler. Uygulamaya `SKStoreReviewController` (Flutter'da `in_app_review` paketi) ekle ve **ilk aylık film izlendikten sonra** göster: en mutlu an.
4. **In-App Events:** "New Year: Start your 2027 film" gibi etkinlikler aramada ayrı kart olarak çıkar. Lansman Ocak'a denk gelirse çok etkili olur.
5. **Custom Product Pages:** Reklamlar için ayrı sayfalar oluştur (bebek, köpek, seyahat). Her biri kendi ekran görüntüsü setiyle mevcut UGC videolarına (`baby-first-year`, `dog`) eşlenir.
6. **Product Page Optimization (A/B):** İlk ekran görüntüsünü test et. Örnek: "film oynatıcı" ve "dolu takvim" karşılaştırması.
7. Puanları 3–4 hafta izleyip anahtar kelimeleri güncelle. Promotional Text'i her mevsimde değiştir.
