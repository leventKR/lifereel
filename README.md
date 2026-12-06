# LifeReel

Daily moments → monthly films. Flutter UI + on-device render: Android (Media3) and iOS (AVFoundation).

## Status

**F0–F1** Render motor PoC (normalize + remux)  
**F2** Drift + Riverpod + dikey takvim ızgarası + thumbnail API

## Run

```bash
# Kablosuz ADB bağlantısı
adb connect 192.168.1.4:42607

cd lifereel
flutter run -d <android-device>
```

Takvimde ⋮ → **Demo günleri ekle** (normalize + thumb seed)  
⋮ → **Motor PoC** (F1 test ekranı)

## iOS

Render engine: `ios/Runner/RenderEngine.swift` (AVFoundation + CoreImage port of
`android/.../render/*.kt`), Pigeon host in `ios/Runner/RenderHostApiImpl.swift`.
Same clip contract: 1080×1920, 30 fps, 1 s H.264 + AAC 48 kHz stereo.

Build needs macOS + Xcode (iOS 15+):

```bash
flutter pub get
cd ios && pod install && cd ..   # only if Flutter falls back to CocoaPods
flutter run -d <iphone> --dart-define=REVENUECAT_IOS_KEY=appl_xxx
```

Pigeon regen (writes Dart, Kotlin and Swift): `dart run pigeon --input pigeons/render_api.dart`

Differences from Android: month/span renders run in-process (no WorkManager or
completion notification); iOS gives ~30 s of background time, so long renders
may need the app in the foreground. Stored file paths are rebased automatically
when iOS moves the app container after an update.

## Redmi Note 8 — F1 (2026-10-13)

| Metric | Result | Target |
|--------|--------|--------|
| Avg normalize | 1488 ms | ≤ 1500 ms |
| Remux | 3611 ms (no fallback) | ≤ 3000 ms |
| Output duration | 30.003 s | 30 s ± 50 ms |
| Tracks | video+audio on all clips | required |

## Release builds

### One-time setup
1. **Upload key (Android):** create it once and keep it (and its passwords) somewhere safe outside the repo.
   ```bash
   keytool -genkey -v -keystore ../lifereel-keys/lifereel-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
   Copy `android/key.properties.example` to `android/key.properties` and fill it in (git-ignored).
   Enable **Play App Signing** in Play Console; this key only signs uploads.
2. **Firebase:** `dart pub global activate flutterfire_cli`, then
   `flutterfire configure --project=<id> --platforms=android,ios --android-package-name=com.turtek.lifereel --ios-bundle-id=com.turtek.lifereel`.
   This replaces the placeholder `lib/firebase_options.dart`, adds `google-services.json` /
   `GoogleService-Info.plist` and the Gradle plugins. Until then Analytics/Crashlytics are no-ops.
   On iOS also add the Crashlytics dSYM upload run script (FlutterFire prints the steps).
3. **RevenueCat:** in the RevenueCat dashboard enable *Integrations → Firebase* so trial,
   renewal and cancellation events reach Analytics (the app sends the Firebase app instance ID).
4. **Legal site:** publish `store/site/` (see `store/site/README.md`).

### Build
```bash
# Android (upload to Play Console)
flutter build appbundle --release \
  --dart-define=REVENUECAT_ANDROID_KEY=goog_xxx

# iOS (then Xcode → Product → Archive → Distribute)
flutter build ipa --release \
  --dart-define=REVENUECAT_IOS_KEY=appl_xxx \
  --dart-define=APP_STORE_ID=1234567890
```
Optional: `--dart-define=LEGAL_BASE_URL=https://...` if the legal pages aren't at
`https://lifereel.turtek.com.tr`. Bump `version:` in `pubspec.yaml` (`1.0.0+1` → `1.0.1+2`) for every upload.

Analytics and Crashlytics collect data only in release builds that aren't QA builds (`QA_PLUS`).
