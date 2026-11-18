import 'dart:ui' show PlatformDispatcher;

/// QA builds only (`--dart-define=QA_PRICES=true`, set by `lifereel-qa`'s
/// `python qa.py build`): the test emulator has no Play Store and no
/// RevenueCat key, so store prices never load. These reference prices let AI
/// personas judge the price instead of seeing "—". Release builds never set
/// the flag and always show store prices.
const qaPricesEnabled = bool.fromEnvironment('QA_PRICES');

/// Reference launch prices by store region: yearly / monthly / lifetime.
const qaPriceTable = <String, Map<String, String>>{
  'US': {'yearly': r'$19.99', 'monthly': r'$2.99', 'lifetime': r'$39.99'},
  'CA': {'yearly': r'CA$26.99', 'monthly': r'CA$3.99', 'lifetime': r'CA$54.99'},
  'GB': {'yearly': '£17.99', 'monthly': '£2.49', 'lifetime': '£34.99'},
};

/// Price for [planId] in the device's region (falls back to US), or null when
/// QA prices are off.
String? qaPriceFor(String planId, {String? countryCode}) {
  if (!qaPricesEnabled) return null;
  final region = countryCode ?? PlatformDispatcher.instance.locale.countryCode;
  final table = qaPriceTable[region] ?? qaPriceTable['US']!;
  return table[planId];
}
