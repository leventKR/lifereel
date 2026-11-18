import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifereel/main.dart';
import 'package:lifereel/l10n/app_localizations.dart';
import 'package:lifereel/src/services/paywall_placement.dart';
import 'package:lifereel/src/ui/calendar_page.dart';
import 'package:lifereel/src/ui/onboarding_page.dart';
import 'package:lifereel/src/ui/paywall_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Onboarding shows LifeReel brand on first launch', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: LifeReelApp()));
    await tester.pump();
    await tester.pump();
    expect(find.text('LifeReel'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('Onboarding finishing with Start today opens Paywall, then dismissing opens Calendar', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      paywallPlacementBucketKey: 'onboarding',
    });
    await tester.pumpWidget(const ProviderScope(child: LifeReelApp()));
    await tester.pumpAndSettle();

    // Slide 1 -> Slide 2 (last)
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Slide 2: Tap 'Start today'
    expect(find.text('Start today'), findsOneWidget);
    await tester.tap(find.text('Start today'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    // Paywall should now be displayed
    expect(find.byType(PaywallPage), findsOneWidget);
    expect(find.text('Start 7-day free trial'), findsOneWidget);
    expect(find.text('Continue with watermark'), findsOneWidget);

    // Dismiss Paywall by tapping 'Continue with watermark'
    await tester.tap(find.text('Continue with watermark'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // CalendarPage should now be displayed, with onboarding gone
    expect(find.byType(CalendarPage), findsOneWidget);
    expect(find.byType(OnboardingPage), findsNothing);
  });

  testWidgets('Paywall opens over the calendar, not over onboarding', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      paywallPlacementBucketKey: 'onboarding',
    });
    await tester.pumpWidget(const ProviderScope(child: LifeReelApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start today'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(PaywallPage), findsOneWidget);
    expect(find.byType(OnboardingPage, skipOffstage: false), findsNothing);
  });

  testWidgets('after_first_moment arm: Start today goes straight to Calendar', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      paywallPlacementBucketKey: 'after_first_moment',
    });
    await tester.pumpWidget(const ProviderScope(child: LifeReelApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start today'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(PaywallPage), findsNothing);
    expect(find.byType(CalendarPage), findsOneWidget);
  });

  testWidgets('Paywall shows all three plans without scrolling on a 360x640 phone', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const PaywallPage(fromOnboarding: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    for (final title in ['Yearly', 'Monthly', 'Lifetime']) {
      final rect = tester.getRect(find.text(title));
      expect(rect.bottom, lessThan(screen.height), reason: '$title is below the fold');
    }
    expect(find.byTooltip('Close'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Onboarding skip routes directly to Calendar', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: LifeReelApp()));
    await tester.pumpAndSettle();

    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(CalendarPage), findsOneWidget);
  });
}
