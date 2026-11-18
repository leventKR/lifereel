import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

/// Where the first, unprompted paywall appears.
///
/// A/B test: `onboarding` shows it when onboarding ends (Day-0), while
/// `afterFirstMoment` lets the user save their first moment and shows it right
/// after, once the thumbnail is in the calendar.
enum PaywallPlacement { onboarding, afterFirstMoment }

const paywallPlacementBucketKey = 'lifereel_paywall_placement_bucket';
const paywallPlacementRemoteKey = 'lifereel_paywall_placement_remote';
const firstMomentPaywallShownKey = 'lifereel_first_moment_paywall_shown';

/// Build-time override for QA and screenshots:
/// `--dart-define=PAYWALL_PLACEMENT=onboarding|after_first_moment`.
const _buildOverride = String.fromEnvironment('PAYWALL_PLACEMENT');

/// Remote metadata key on the RevenueCat current offering. Values:
/// `onboarding`, `after_first_moment`, or `split` (default: 50/50 by device).
const paywallPlacementMetadataKey = 'paywall_placement';

PaywallPlacement? parsePaywallPlacement(String? raw) => switch (raw) {
  'onboarding' => PaywallPlacement.onboarding,
  'after_first_moment' => PaywallPlacement.afterFirstMoment,
  _ => null,
};

String paywallPlacementId(PaywallPlacement p) => switch (p) {
  PaywallPlacement.onboarding => 'onboarding',
  PaywallPlacement.afterFirstMoment => 'after_first_moment',
};

/// Resolves the placement: build override, then the remote value cached from
/// RevenueCat, then this device's sticky 50/50 bucket.
Future<PaywallPlacement> resolvePaywallPlacement({Random? random}) async {
  final forced = parsePaywallPlacement(_buildOverride);
  if (forced != null) return forced;
  final prefs = await SharedPreferences.getInstance();
  final remote = parsePaywallPlacement(
    prefs.getString(paywallPlacementRemoteKey),
  );
  if (remote != null) return remote;
  final stored = parsePaywallPlacement(
    prefs.getString(paywallPlacementBucketKey),
  );
  if (stored != null) return stored;
  final bucket = (random ?? Random()).nextBool()
      ? PaywallPlacement.onboarding
      : PaywallPlacement.afterFirstMoment;
  await prefs.setString(paywallPlacementBucketKey, paywallPlacementId(bucket));
  return bucket;
}

/// Caches the remote value (or clears it for `split` / missing).
Future<void> cacheRemotePaywallPlacement(String? raw) async {
  final prefs = await SharedPreferences.getInstance();
  if (parsePaywallPlacement(raw) == null) {
    await prefs.remove(paywallPlacementRemoteKey);
  } else {
    await prefs.setString(paywallPlacementRemoteKey, raw!);
  }
}

/// True once per install, for the `afterFirstMoment` arm only.
Future<bool> takeFirstMomentPaywallSlot() async {
  if (await resolvePaywallPlacement() != PaywallPlacement.afterFirstMoment) {
    return false;
  }
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(firstMomentPaywallShownKey) ?? false) return false;
  await prefs.setBool(firstMomentPaywallShownKey, true);
  return true;
}
