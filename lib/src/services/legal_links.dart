import 'dart:io';

import 'package:url_launcher/url_launcher.dart';

/// Where `store/site/` is published (privacy, terms, support pages).
/// Set in env/app.json (`LEGAL_BASE_URL`), passed with `--dart-define-from-file`.
const _legalBaseUrlDefine = String.fromEnvironment('LEGAL_BASE_URL');

/// Empty in env/app.json means "use the default".
String get legalBaseUrl {
  final url = _legalBaseUrlDefine.trim();
  final base = url.isEmpty ? 'https://lifereel.turtek.com.tr' : url;
  return base.endsWith('/') ? base.substring(0, base.length - 1) : base;
}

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
