import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifereel/src/providers.dart';
import 'package:lifereel/src/services/analytics.dart';
import 'package:lifereel/src/ui/paywall_page.dart';

Future<bool> ensurePlus(
  BuildContext context,
  WidgetRef ref, {
  String? reason,
}) async {
  if (ref.read(plusProvider)) return true;
  await showPaywall(context, ref, reason: reason);
  return ref.read(plusProvider);
}

Future<bool?> showPaywall(
  BuildContext context,
  WidgetRef ref, {
  String? reason,
  bool fromOnboarding = false,
}) {
  Analytics.log('paywall_view', {
    'source': fromOnboarding ? 'onboarding' : 'in_app',
  });
  return Navigator.of(context).push<bool>(
    PageRouteBuilder<bool>(
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (context, animation, secondary) {
        return FadeTransition(
          opacity: animation,
          child: PaywallPage(
            reason: reason,
            fromOnboarding: fromOnboarding,
          ),
        );
      },
    ),
  );
}
