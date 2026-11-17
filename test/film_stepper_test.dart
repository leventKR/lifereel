import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/film_stepper.dart';

import 'test_l10n.dart';

void main() {
  Widget wrap(Widget child, {ThemeData? theme}) {
    return l10nApp(
      theme: theme ?? buildLifeReelTheme(LifeReelPalette.dark),
      home: Scaffold(body: child),
    );
  }

  group('FilmStepper Widget Tests', () {
    testWidgets('renders all step labels and active step indicator', (tester) async {
      await tester.pumpWidget(
        wrap(
          const FilmStepper(
            current: FilmStep.music,
            labels: ['Check', 'Music', 'Create'],
          ),
        ),
      );

      expect(find.text('Check'), findsOneWidget);
      expect(find.text('Music'), findsOneWidget);
      expect(find.text('Create'), findsOneWidget);

      // Completed step (Check) has check icon
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      // Pending step shows number 3
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('allows tapping on completed step to navigate back', (tester) async {
      FilmStep? tapped;
      await tester.pumpWidget(
        wrap(
          FilmStepper(
            current: FilmStep.music,
            labels: const ['Check', 'Music', 'Create'],
            onStepTap: (step) => tapped = step,
          ),
        ),
      );

      await tester.tap(find.text('Check'));
      expect(tapped, equals(FilmStep.check));

      // Tapping current or future step does not trigger callback
      tapped = null;
      await tester.tap(find.text('Create'));
      expect(tapped, isNull);
    });

    testWidgets('shows failed state on current step if failed is true', (tester) async {
      await tester.pumpWidget(
        wrap(
          const FilmStepper(
            current: FilmStep.render,
            labels: ['Check', 'Music', 'Create'],
            failed: true,
          ),
        ),
      );

      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    });

    testWidgets('renders properly with large text scale without overflow', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        l10nApp(
          theme: buildLifeReelTheme(LifeReelPalette.light),
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
            child: const Scaffold(
              body: FilmStepper(
                current: FilmStep.check,
                labels: ['Check', 'Music', 'Create'],
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Check'), findsOneWidget);
    });
  });
}
