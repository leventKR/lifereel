import 'dart:io';

/// RevenueCat public SDK keys, from env/app.json
/// (`flutter run --dart-define-from-file=env/app.json`).
/// Public keys are safe to ship and to commit.
const revenueCatAndroidApiKey = String.fromEnvironment(
  'REVENUECAT_ANDROID_KEY',
  defaultValue: 'goog_REPLACE_ME',
);

const revenueCatIosApiKey = String.fromEnvironment(
  'REVENUECAT_IOS_KEY',
  defaultValue: 'appl_REPLACE_ME',
);

const plusEntitlementId = 'plus';
const plusMonthlyProductId = 'lifereel_plus_monthly';
const plusYearlyProductId = 'lifereel_plus_yearly';

/// Non-consumable one-time product. Shown only while it is in the current
/// RevenueCat offering (founding-member window is controlled there).
const plusLifetimeProductId = 'lifereel_plus_lifetime';

/// Key for the store this build runs against (Play on Android, App Store on iOS).
String get revenueCatApiKey =>
    Platform.isIOS ? revenueCatIosApiKey : revenueCatAndroidApiKey;

bool get revenueCatKeyConfigured {
  final key = revenueCatApiKey.trim();
  return key.isNotEmpty && !key.contains('REPLACE_ME');
}
