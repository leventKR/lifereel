import 'dart:io';

/// RevenueCat public SDK keys. Override at build time:
/// `--dart-define=REVENUECAT_ANDROID_KEY=goog_xxx`
/// `--dart-define=REVENUECAT_IOS_KEY=appl_xxx`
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

bool get revenueCatKeyConfigured =>
    revenueCatApiKey.isNotEmpty && !revenueCatApiKey.contains('REPLACE_ME');
