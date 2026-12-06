import 'dart:io';

import 'package:url_launcher/url_launcher.dart';

/// Where `store/site/` is published (privacy, terms, support pages).
/// Override at build time: `--dart-define=LEGAL_BASE_URL=https://example.com/lifereel`
const legalBaseUrl = String.fromEnvironment(
  'LEGAL_BASE_URL',
  defaultValue: 'https://lifereel.turtek.com.tr',
);

/// Language-specific pages: `/privacy.html` (EN) and `/tr/privacy.html` (TR).
Uri legalPageUri(String page, String languageCode) {
  final prefix = languageCode == 'tr' ? '/tr' : '';
  return Uri.parse('$legalBaseUrl$prefix/$page.html');
}

Uri privacyPolicyUri(String languageCode) =>
    legalPageUri('privacy', languageCode);

/// Our terms page; it also links Apple's standard EULA for iOS purchases.
Uri termsOfUseUri(String languageCode) => legalPageUri('terms', languageCode);

Uri supportUri(String languageCode) => legalPageUri('support', languageCode);

/// The store's own subscription management screen.
Uri get manageSubscriptionsUri => Platform.isIOS
    ? Uri.parse('https://apps.apple.com/account/subscriptions')
    : Uri.parse(
        'https://play.google.com/store/account/subscriptions?package=com.turtek.lifereel',
      );

/// Opens [uri] outside the app; returns false when nothing could open it.
Future<bool> openExternal(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
