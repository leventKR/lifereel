import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/paywall_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildSubject({String? reason, bool fromOnboarding = false}) {
    return ProviderScope(
      child: l10nApp(
        theme: buildLifeReelTheme(),
        home: PaywallPage(
          reason: reason,
          fromOnboarding: fromOnboarding,
        ),
      ),
    );
  }

  group('PaywallPage Widget Tests', () {
    testWidgets('renders brand title, plans, restore and action buttons', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildSubject(reason: 'Annual film comes with Plus'));
      await tester.pumpAndSettle();

      // Brand headers
      expect(find.text('LifeReel'), findsOneWidget);
      expect(find.text('Plus'), findsOneWidget);
      expect(find.text('Annual film comes with Plus'), findsOneWidget);

      // Plans
      expect(find.text('Yearly'), findsOneWidget);
      expect(find.text('Monthly'), findsOneWidget);
      expect(find.text('Lifetime'), findsOneWidget);
      expect(find.text('Best value'), findsOneWidget);
      expect(find.text('Founding member'), findsOneWidget);

      // Yearly is preselected and carries the 7-day trial.
      expect(find.text('7 days free, then billed yearly'), findsOneWidget);

      // Buttons
      expect(find.text('Start 7-day free trial'), findsOneWidget);
      expect(find.text('Restore purchase'), findsOneWidget);
      expect(find.text('Stay free for now'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('shows custom text and labels when opened from onboarding', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildSubject(fromOnboarding: true));
      await tester.pumpAndSettle();

      expect(find.text('Start 7-day free trial'), findsOneWidget);
      expect(find.text('Continue with watermark'), findsOneWidget);
    });

    testWidgets('tapping buy shows error message when store is unconfigured', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      // Tap buy button
      await tester.tap(find.text('Start 7-day free trial'));
      await tester.pumpAndSettle();

      // Error message should appear on UI
      expect(find.text('The store product is not connected yet.'), findsOneWidget);
    });

    testWidgets('monthly has no trial: CTA and hint change when selected', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Monthly'));
      await tester.pumpAndSettle();
      expect(find.text('Upgrade to Plus'), findsOneWidget);
      expect(find.text('Billed monthly · cancel anytime'), findsOneWidget);

      await tester.tap(find.text('Lifetime'));
      await tester.pumpAndSettle();
      expect(find.text('One-time purchase · yours forever'), findsOneWidget);
    });

    testWidgets('tapping restore shows error message when store is unconfigured', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      // Tap restore button
      await tester.tap(find.text('Restore purchase'));
      await tester.pumpAndSettle();

      expect(find.text('The store product is not connected yet.'), findsOneWidget);
    });
  });
}
