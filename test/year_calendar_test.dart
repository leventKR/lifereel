import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifereel/src/data/app_database.dart';
import 'package:lifereel/src/providers.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/calendar_page.dart';
import 'package:lifereel/src/ui/month_grid.dart';
import 'package:lifereel/src/ui/thumb_cache.dart';
import 'package:lifereel/src/ui/tr_dates.dart';
import 'package:lifereel/src/ui/year_month_list.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const locale = Locale('en');

  group('thumb decode helpers', () {
    test('monthCellWidth matches MonthGrid slot math', () {
      expect(monthCellWidth(360), closeTo((360 - 32) / 7 - 6, 1e-9));
    });

    test('thumbImageProvider caps decode width at 180', () {
      final provider = thumbImageProvider(
        '/thumbs/day.jpg',
        cellWidth: 120,
        dpr: 3,
      );
      expect(provider, isA<ResizeImage>());
      final resize = provider as ResizeImage;
      expect(resize.width, kThumbMaxDecodeWidth);
      expect(resize.height, isNull);
    });
  });

  group('year month layout math', () {
    test('offsets are cumulative and match each month extent', () {
      final months = [
        for (var i = 0; i < 12; i++) DateTime(2026, i + 1, 1),
      ];
      final offsets = monthOffsets(months, 360);

      expect(offsets.length, months.length);
      expect(offsets.first, 0);
      for (var i = 0; i < months.length; i++) {
        final extent = monthExtent(360, months[i]);
        expect(extent, greaterThan(kMonthHeaderExtent));
        if (i + 1 < months.length) {
          expect(offsets[i + 1] - offsets[i], closeTo(extent, 1e-9));
        }
      }
    });

    test('monthIndexForOffset finds the section that owns the offset', () {
      final months = [
        for (var i = 0; i < 12; i++) DateTime(2026, i + 1, 1),
      ];
      final offsets = monthOffsets(months, 360);

      for (var i = 0; i < months.length; i++) {
        expect(monthIndexForOffset(offsets, offsets[i]), i);
        expect(monthIndexForOffset(offsets, offsets[i] + 1), i);
      }
      expect(
        monthIndexForOffset(offsets, offsets.last + 1000),
        months.length - 1,
      );
    });
  });

  testWidgets('month heading scrolls with its grid (no sticky duplicate)',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final months = [
      for (var i = 0; i < 12; i++) DateTime(2026, i + 1, 1),
    ];
    var visibleIndex = 0;

    await tester.pumpWidget(
      l10nApp(
        theme: buildLifeReelTheme(),
        home: Scaffold(
          body: YearMonthList(
            months: months,
            initialIndex: 0,
            channelId: 1,
            momentsByDay: {},
            channelColor: Colors.amber,
            busyDayIds: const {},
            onDayTap: (_) {},
            onFilmSelected: (_, _) {},
            onMonthVisible: (index) => visibleIndex = index,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final janName = monthsFor(locale)[0];
    final febName = monthsFor(locale)[1];
    expect(find.text(janName), findsOneWidget);

    // Partial scroll within January: without a sticky overlay the month name
    // must still appear exactly once (not duplicated by a pinned header).
    await tester.drag(find.byType(YearMonthList), const Offset(0, -120));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(janName), findsOneWidget);
    expect(visibleIndex, 0);

    // Jump past January so February owns the upper third of the viewport.
    final list = find.byType(YearMonthList);
    final width = tester.getSize(list).width;
    final janExtent = monthExtent(width, months[0]);
    final position =
        tester.state<ScrollableState>(find.byType(Scrollable)).position;
    position.jumpTo(janExtent + 40);
    await tester.pumpAndSettle();

    expect(find.text(febName), findsOneWidget);
    expect(visibleIndex, 1);
  });

  testWidgets('jumpToken forces scroll back to initialIndex', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final months = [
      for (var i = 0; i < 12; i++) DateTime(2026, i + 1, 1),
    ];
    var jumpToken = 0;
    var visibleIndex = 0;

    Widget buildList() => l10nApp(
          theme: buildLifeReelTheme(),
          home: Scaffold(
            body: YearMonthList(
              months: months,
              initialIndex: 0,
              channelId: 1,
              momentsByDay: {},
              channelColor: Colors.amber,
              busyDayIds: const {},
              onDayTap: (_) {},
              onFilmSelected: (_, _) {},
              onMonthVisible: (index) => visibleIndex = index,
              jumpToken: jumpToken,
            ),
          ),
        );

    await tester.pumpWidget(buildList());
    await tester.pumpAndSettle();

    final list = find.byType(YearMonthList);
    final width = tester.getSize(list).width;
    final janExtent = monthExtent(width, months[0]);
    final position =
        tester.state<ScrollableState>(find.byType(Scrollable)).position;
    position.jumpTo(janExtent + 40);
    await tester.pumpAndSettle();
    expect(visibleIndex, 1);

    jumpToken = 1;
    await tester.pumpWidget(buildList());
    await tester.pumpAndSettle();

    expect(
      tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels,
      closeTo(0, 1),
    );
    expect(find.text(monthsFor(locale)[0]), findsOneWidget);
  });

  testWidgets('year view lazily builds only a window of month grids',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: l10nApp(
          theme: buildLifeReelTheme(),
          home: const CalendarPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final builtMonths = find.byType(MonthGrid).evaluate().length;
    expect(builtMonths, greaterThan(0));
    expect(builtMonths, lessThan(12));

    final now = DateTime.now();
    final currentName = monthsFor(locale)[now.month - 1];
    expect(find.textContaining(currentName), findsWidgets);

    // Unmount the scope before the test ends so drift can cancel its query
    // streams while the fake async zone is still running.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
