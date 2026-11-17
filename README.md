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
