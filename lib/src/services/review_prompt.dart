import 'dart:io';

import 'package:in_app_review/in_app_review.dart';
import 'package:lifereel/src/services/analytics.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _reviewAskedKey = 'lifereel_review_asked';

/// Numeric App Store ID (App Store Connect → App Information → Apple ID).
/// Needed only for the "Rate LifeReel" link on iOS:
/// `--dart-define=APP_STORE_ID=1234567890`
const appStoreId = String.fromEnvironment('APP_STORE_ID');

/// Android opens the Play listing by package name; iOS needs [appStoreId].
bool get canOpenStoreListing => !Platform.isIOS || appStoreId.isNotEmpty;

/// Asks for a rating once per install, right after the user has watched their
/// first month film to the end: the happiest moment in the app. The stores
/// decide whether the dialog actually shows (Apple: at most 3 times a year).
Future<void> maybeAskForReview() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_reviewAskedKey) ?? false) return;
    final review = InAppReview.instance;
    if (!await review.isAvailable()) return;
    await prefs.setBool(_reviewAskedKey, true);
    // Let the month page settle after the player closes.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    await review.requestReview();
    Analytics.log('review_prompt');
  } catch (_) {}
}

/// Settings → "Rate LifeReel": always opens the store page.
Future<void> openStoreListing() async {
  try {
    await InAppReview.instance.openStoreListing(
      appStoreId: appStoreId.isEmpty ? null : appStoreId,
    );
  } catch (_) {}
}
