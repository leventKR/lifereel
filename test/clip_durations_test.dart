import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifereel/src/data/app_database.dart';
import 'package:lifereel/src/services/clip_durations.dart';

void main() {
  group('ClipDurations', () {
    test('every option is a whole number of 30 fps frames', () {
      for (final ms in ClipDurations.optionsMs) {
        expect(ms * ClipDurations.frameRate % 1000, 0, reason: '$ms ms');
      }
      expect(
        ClipDurations.optionsMs.map(ClipDurations.frames).toList(),
        [30, 36, 45, 60, 75],
      );
    });

    test('only 1 s is free', () {
      expect(ClipDurations.isFree(1000), isTrue);
      for (final ms in ClipDurations.optionsMs.skip(1)) {
        expect(ClipDurations.isFree(ms), isFalse);
      }
    });

    test('fitToVideo picks the longest option that fits', () {
      expect(ClipDurations.fitToVideo(2500, 1800), 1500);
      expect(ClipDurations.fitToVideo(2500, 10000), 2500);
      expect(ClipDurations.fitToVideo(1200, 10000), 1200);
      expect(ClipDurations.fitToVideo(2000, 900), 1000);
    });

    test('totalMs sums mixed days', () {
      expect(ClipDurations.totalMs([2000, 1200, 1000, 2500]), 6700);
      expect(ClipDurations.totalMs([null, 1500]), 2500);
      expect(ClipDurations.totalMs(const []), 0);
    });

    test('labels', () {
      expect(ClipDurations.label(1000), '1');
      expect(ClipDurations.label(1200), '1.2');
      expect(ClipDurations.label(2500), '2.5');
    });
  });

  group('DayMoments.durationMs', () {
    late AppDatabase db;

    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    DayMomentsCompanion moment(String dayId, {int? durationMs}) =>
        DayMomentsCompanion.insert(
          channelId: 1,
          dayId: dayId,
          sourceKind: 'video',
          effectId: 0,
          clipPath: '/clips/$dayId.mp4',
          thumbPath: '/thumbs/$dayId.jpg',
          durationMs:
              durationMs == null ? const Value.absent() : Value(durationMs),
        );

    test('defaults to 1 s and stores Plus lengths', () async {
      await db.upsertMoment(moment('2026-11-01'));
      await db.upsertMoment(moment('2026-11-02', durationMs: 2500));
      final rows = await db.momentsInMonth(channelId: 1, yearMonth: '2026-11');
      final byDay = {for (final r in rows) r.dayId: r.durationMs};
      expect(byDay['2026-11-01'], 1000);
      expect(byDay['2026-11-02'], 2500);
    });

    test('re-adding a day updates its length', () async {
      await db.upsertMoment(moment('2026-11-03', durationMs: 2000));
      await db.upsertMoment(moment('2026-11-03', durationMs: 1200));
      final rows = await db.momentsInMonth(channelId: 1, yearMonth: '2026-11');
      expect(rows.single.durationMs, 1200);
    });
  });
}
