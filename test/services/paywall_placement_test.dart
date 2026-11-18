import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifereel/src/services/paywall_placement.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('assigns a sticky bucket on first launch', () async {
    final first = await resolvePaywallPlacement(random: Random(1));
    for (var seed = 0; seed < 5; seed++) {
      expect(await resolvePaywallPlacement(random: Random(seed)), first);
    }
  });

  test('both arms are reachable', () async {
    final seen = <PaywallPlacement>{};
    for (var seed = 0; seed < 20; seed++) {
      SharedPreferences.setMockInitialValues({});
      seen.add(await resolvePaywallPlacement(random: Random(seed)));
    }
    expect(seen, PaywallPlacement.values.toSet());
  });

  test('remote value wins over the local bucket; split clears it', () async {
    SharedPreferences.setMockInitialValues({
      paywallPlacementBucketKey: 'onboarding',
    });
    await cacheRemotePaywallPlacement('after_first_moment');
    expect(await resolvePaywallPlacement(), PaywallPlacement.afterFirstMoment);
    await cacheRemotePaywallPlacement('split');
    expect(await resolvePaywallPlacement(), PaywallPlacement.onboarding);
  });

  test('first-moment paywall shows once, only for its arm', () async {
    SharedPreferences.setMockInitialValues({
      paywallPlacementBucketKey: 'after_first_moment',
    });
    expect(await takeFirstMomentPaywallSlot(), isTrue);
    expect(await takeFirstMomentPaywallSlot(), isFalse);

    SharedPreferences.setMockInitialValues({
      paywallPlacementBucketKey: 'onboarding',
    });
    expect(await takeFirstMomentPaywallSlot(), isFalse);
  });
}
