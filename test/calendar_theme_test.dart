import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/tr_dates.dart';
import 'package:lifereel/src/ui/year_month_list.dart';

import 'test_l10n.dart';

void main() {
  group('LifeReelPalette equality and hashCode', () {
    test('identical palettes are equal and have same hashCode', () {
      expect(LifeReelPalette.dark, equals(LifeReelPalette.dark));
      expect(LifeReelPalette.light, equals(LifeReelPalette.light));
      expect(
        LifeReelPalette.dark.hashCode,
        equals(LifeReelPalette.dark.hashCode),
      );
    });

    test('dark and light palettes are not equal and have distinct hashCodes', () {
      expect(LifeReelPalette.dark == LifeReelPalette.light, isFalse);
      expect(
        LifeReelPalette.dark.hashCode,
        isNot(equals(LifeReelPalette.light.hashCode)),
      );
    });
  });

  group('MonthHeading', () {
    final testMonth = DateTime(2026, 10, 1);
    const locale = Locale('en');

    testWidgets('renders month name, film action and weekday labels',
        (tester) async {
      await tester.pumpWidget(
        l10nApp(
          theme: buildLifeReelTheme(),
          home: Scaffold(
            body: MonthHeading(
              month: testMonth,
              color: Colors.amber,
              onSelected: (_) {},
            ),
          ),
        ),
      );

      // Month name and year are separate texts (year is muted).
      expect(find.text(monthsFor(locale)[testMonth.month - 1]), findsOneWidget);
      expect(find.text('${testMonth.year}'), findsOneWidget);
      expect(find.text('Films'), findsOneWidget);
      for (final weekday in weekdaysFor(locale)) {
        expect(find.text(weekday), findsOneWidget);
      }
    });

    testWidgets('film menu reports the selected action', (tester) async {
      String? selected;
      await tester.pumpWidget(
        l10nApp(
          theme: buildLifeReelTheme(),
          home: Scaffold(
            body: MonthHeading(
              month: testMonth,
              color: Colors.amber,
              onSelected: (value) => selected = value,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Films'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text('Monthly film (${formatMonth(testMonth, locale)})'),
      );
      await tester.pumpAndSettle();

      expect(selected, 'month');
    });
  });
}
