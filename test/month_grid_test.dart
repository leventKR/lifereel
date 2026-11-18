import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/month_grid.dart';

import 'test_l10n.dart';

void main() {
  testWidgets('month grid shrinks rows to fit availableHeight', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<double> heightFor(double? available) async {
      await tester.pumpWidget(
        l10nApp(
          theme: buildLifeReelTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: MonthGrid(
                // November 2026 spans 6 rows (starts on a Sunday).
                month: DateTime(2026, 11),
                channelId: 1,
                momentsByDay: const {},
                channelColor: const Color(0xFFE8D5A3),
                availableHeight: available,
              ),
            ),
          ),
        ),
      );
      return tester.getSize(find.byType(MonthGrid)).height;
    }

    final natural = await heightFor(null);
    final fitted = await heightFor(360);
    expect(fitted, lessThan(natural));
    expect(fitted, lessThanOrEqualTo(360.5));
    // Never shorter than the minimum row height, even with no room.
    final floor = await heightFor(100);
    expect(floor, greaterThanOrEqualTo(6 * 48));
  });

  testWidgets('month grid lays out day numbers', (tester) async {
    await tester.pumpWidget(
      l10nApp(
        theme: buildLifeReelTheme(),
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: MonthGrid(
                  month: DateTime(2026, 10),
                  channelId: 1,
                  momentsByDay: const {},
                  channelColor: Color(0xFFE8D5A3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('1'), findsOneWidget);
    expect(tester.getSize(find.byType(MonthGrid)).height, greaterThan(200));
    expect(tester.getSize(find.text('1')).height, greaterThan(8));
  });

  testWidgets('year month shows day numbers at phone width', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      l10nApp(
        theme: buildLifeReelTheme(),
        home: const Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverMainAxisGroup(
                slivers: [
                  SliverToBoxAdapter(child: _OctoberBlock()),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('1'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    expect(tester.getSize(find.text('1')).height, greaterThan(8));
    expect(tester.getSize(find.text('15')).height, greaterThan(8));
  });

  testWidgets('grid waits when the parent width is zero', (tester) async {
    await tester.pumpWidget(
      l10nApp(
        theme: buildLifeReelTheme(),
        home: MediaQuery(
          data: const MediaQueryData(size: Size(360, 640)),
          child: Scaffold(
            body: SizedBox(
              width: 0,
              child: MonthGrid(
                month: DateTime(2026, 10),
                channelId: 1,
                momentsByDay: {},
                channelColor: Color(0xFFE8D5A3),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('1'), findsNothing);
    expect(tester.getSize(find.byType(MonthGrid)).height, 0);
  });
}

class _OctoberBlock extends StatelessWidget {
  const _OctoberBlock();

  @override
  Widget build(BuildContext context) {
    return MonthGrid(
      month: DateTime(2026, 10),
      channelId: 1,
      momentsByDay: {},
      channelColor: Color(0xFFE8D5A3),
    );
  }
}
