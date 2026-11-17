import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifereel/src/ui/month_name_strip.dart';

import 'test_l10n.dart';

void main() {
  testWidgets('strip fits about four names and selects the tapped month', (
    tester,
  ) async {
    final months = [for (var m = 1; m <= 8; m++) DateTime(2026, m, 1)];
    var selected = 3;
    await tester.pumpWidget(
      l10nApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return SizedBox(
                height: 72,
                child: MonthNameStrip(
                  months: months,
                  selectedIndex: selected,
                  color: const Color(0xFFE8D5A3),
                  onSelected: (index) => setState(() => selected = index),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Apr'), findsOneWidget);
    expect(find.text('May'), findsOneWidget);

    final width = tester.getSize(find.byType(MonthNameStrip)).width;
    final apr = tester.getTopLeft(find.text('Apr')).dx;
    final may = tester.getTopLeft(find.text('May')).dx;
    expect(may, greaterThan(apr));
    expect(may - apr, closeTo(width / MonthNameStrip.visibleCount, 8));

    await tester.tap(find.text('May'));
    await tester.pumpAndSettle();
    expect(selected, 4);
  });

  testWidgets('duplicate month names show the year', (tester) async {
    final months = [DateTime(2025, 10, 1), DateTime(2026, 10, 1)];
    await tester.pumpWidget(
      l10nApp(
        home: Scaffold(
          body: SizedBox(
            height: 72,
            child: MonthNameStrip(
              months: months,
              selectedIndex: 1,
              color: const Color(0xFFE8D5A3),
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Oct'), findsNWidgets(2));
    expect(find.text("'25"), findsOneWidget);
    expect(find.text("'26"), findsOneWidget);
  });
}
