import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifereel/src/data/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('AppDatabase - Channels', () {
    test('initializes with default "My Life" channel', () async {
      final defaultChan = await db.defaultChannel();
      expect(defaultChan.name, 'My Life');
      expect(defaultChan.colorArgb, 0xFFE8D5A3);

      final allChannels = await db.select(db.channels).get();
      expect(allChannels.length, 1);
    });

    test('createChannel adds a new channel with trimmed name and properties', () async {
      final id = await db.createChannel(
        name: '  Ailem  ',
        colorArgb: 0xFF123456,
        avatarPath: '/path/avatar.jpg',
      );

      final chan = await (db.select(db.channels)..where((t) => t.id.equals(id))).getSingle();
      expect(chan.name, 'Ailem');
      expect(chan.colorArgb, 0xFF123456);
      expect(chan.avatarPath, '/path/avatar.jpg');
    });

    test('updateChannel updates fields correctly', () async {
      final id = await db.createChannel(
        name: 'Tatil',
        colorArgb: 0xFF00FF00,
      );

      final updated = await db.updateChannel(
        id: id,
        name: 'Yaz Tatili',
        colorArgb: 0xFF0000FF,
        avatarPath: const Value('/new/avatar.png'),
      );
      expect(updated, isTrue);

      final chan = await (db.select(db.channels)..where((t) => t.id.equals(id))).getSingle();
      expect(chan.name, 'Yaz Tatili');
      expect(chan.colorArgb, 0xFF0000FF);
      expect(chan.avatarPath, '/new/avatar.png');
    });

    test('deleteChannel fails if only one channel remains', () async {
      final defaultChan = await db.defaultChannel();
      final deleted = await db.deleteChannel(defaultChan.id);
      expect(deleted, isFalse);

      final all = await db.select(db.channels).get();
      expect(all.length, 1);
    });

    test('deleteChannel cascades and deletes associated moments and caches', () async {
      final chanId = await db.createChannel(name: 'Proje', colorArgb: 0xFF999999);

      // Add moment
      await db.upsertMoment(
        DayMomentsCompanion.insert(
          channelId: chanId,
          dayId: '2026-10-01',
          sourceKind: 'video',
          effectId: 1,
          clipPath: '/clips/proje_1.mp4',
          thumbPath: '/thumbs/proje_1.jpg',
        ),
      );

      // Add month cache
      await db.saveMonthRender(
        channelId: chanId,
        yearMonth: '2026-10',
        outputPath: '/renders/proje_2026_10.mp4',
      );

      // Delete channel
      final deleted = await db.deleteChannel(chanId);
      expect(deleted, isTrue);

      // Verify moments and caches are cleared for that channel
      final moments = await (db.select(db.dayMoments)..where((t) => t.channelId.equals(chanId))).get();
      expect(moments, isEmpty);

      final caches = await (db.select(db.monthCaches)..where((t) => t.channelId.equals(chanId))).get();
      expect(caches, isEmpty);
    });
  });

  group('AppDatabase - DayMoments & Caches', () {
    late int defaultChanId;

    setUp(() async {
      final chan = await db.defaultChannel();
      defaultChanId = chan.id;
    });

    test('upsertMoment inserts moment, link, and marks month & year dirty', () async {
      await db.upsertMoment(
        DayMomentsCompanion.insert(
          channelId: defaultChanId,
          dayId: '2026-05-15',
          sourceKind: 'video',
          effectId: 2,
          clipPath: '/clips/c1.mp4',
          thumbPath: '/thumbs/t1.jpg',
        ),
      );

      final moments = await db.momentsInMonth(
        channelId: defaultChanId,
        yearMonth: '2026-05',
      );
      expect(moments.length, 1);
      expect(moments.first.dayId, '2026-05-15');
      expect(moments.first.effectId, 2);

      // Check month cache dirty
      final mCache = await db.monthCache(defaultChanId, '2026-05');
      expect(mCache, isNotNull);
      expect(mCache!.dirty, isTrue);

      // Check year cache dirty
      final yCache = await (db.select(db.yearCaches)
            ..where((t) => t.channelId.equals(defaultChanId) & t.year.equals(2026)))
          .getSingleOrNull();
      expect(yCache, isNotNull);
      expect(yCache!.dirty, isTrue);
    });

    test('upsertMoment on same day updates existing row instead of duplicate', () async {
      await db.upsertMoment(
        DayMomentsCompanion.insert(
          channelId: defaultChanId,
          dayId: '2026-05-15',
          sourceKind: 'video',
          effectId: 1,
          clipPath: '/clips/first.mp4',
          thumbPath: '/thumbs/first.jpg',
        ),
      );

      // Overwrite same day
      await db.upsertMoment(
        DayMomentsCompanion.insert(
          channelId: defaultChanId,
          dayId: '2026-05-15',
          sourceKind: 'photo',
          effectId: 3,
          clipPath: '/clips/updated.mp4',
          thumbPath: '/thumbs/updated.jpg',
        ),
      );

      final moments = await db.momentsInMonth(
        channelId: defaultChanId,
        yearMonth: '2026-05',
      );
      expect(moments.length, 1);
      expect(moments.first.sourceKind, 'photo');
      expect(moments.first.effectId, 3);
      expect(moments.first.clipPath, '/clips/updated.mp4');
    });

    test('effectOnPreviousDay returns effect from yesterday if present', () async {
      await db.upsertMoment(
        DayMomentsCompanion.insert(
          channelId: defaultChanId,
          dayId: '2026-05-14',
          sourceKind: 'video',
          effectId: 7,
          clipPath: '/clips/14.mp4',
          thumbPath: '/thumbs/14.jpg',
        ),
      );

      final prevEffect = await db.effectOnPreviousDay(defaultChanId, '2026-05-15');
      expect(prevEffect, 7);

      final noPrev = await db.effectOnPreviousDay(defaultChanId, '2026-05-20');
      expect(noPrev, isNull);
    });

    test('deleteMoment removes row, link, marks dirty, and identifies orphan media', () async {
      await db.upsertMoment(
        DayMomentsCompanion.insert(
          channelId: defaultChanId,
          dayId: '2026-05-15',
          sourceKind: 'video',
          effectId: 1,
          clipPath: '/clips/unique_clip.mp4',
          thumbPath: '/thumbs/unique_thumb.jpg',
        ),
      );

      final moment = (await db.momentsInMonth(channelId: defaultChanId, yearMonth: '2026-05')).first;

      final result = await db.deleteMoment(moment.id);
      expect(result.clipPath, '/clips/unique_clip.mp4');
      expect(result.thumbPath, '/thumbs/unique_thumb.jpg');

      final remaining = await db.momentsInMonth(channelId: defaultChanId, yearMonth: '2026-05');
      expect(remaining, isEmpty);
    });

    test('watchMomentsInYear emits only moments for that year', () async {
      await db.upsertMoment(
        DayMomentsCompanion.insert(
          channelId: defaultChanId,
          dayId: '2025-12-31',
          sourceKind: 'photo',
          effectId: 1,
          clipPath: '/clips/2025.mp4',
          thumbPath: '/thumbs/2025.jpg',
        ),
      );
      await db.upsertMoment(
        DayMomentsCompanion.insert(
          channelId: defaultChanId,
          dayId: '2026-01-01',
          sourceKind: 'photo',
          effectId: 1,
          clipPath: '/clips/2026a.mp4',
          thumbPath: '/thumbs/2026a.jpg',
        ),
      );
      await db.upsertMoment(
        DayMomentsCompanion.insert(
          channelId: defaultChanId,
          dayId: '2026-06-15',
          sourceKind: 'video',
          effectId: 2,
          clipPath: '/clips/2026b.mp4',
          thumbPath: '/thumbs/2026b.jpg',
        ),
      );

      final in2026 = await db.watchMomentsInYear(defaultChanId, 2026).first;
      expect(in2026.map((m) => m.dayId).toSet(), {
        '2026-01-01',
        '2026-06-15',
      });

      final in2025 = await db.watchMomentsInYear(defaultChanId, 2025).first;
      expect(in2025.map((m) => m.dayId).toList(), ['2025-12-31']);

      final all = await db.watchMoments(defaultChanId).first;
      expect(all.length, 3);
    });

    test('saveMonthRender and saveYearRender set dirty=false and update path', () async {
      await db.saveMonthRender(
        channelId: defaultChanId,
        yearMonth: '2026-05',
        outputPath: '/renders/month_05.mp4',
      );

      final mCache = await db.monthCache(defaultChanId, '2026-05');
      expect(mCache?.dirty, isFalse);
      expect(mCache?.outputPath, '/renders/month_05.mp4');

      await db.saveYearRender(
        channelId: defaultChanId,
        year: 2026,
        outputPath: '/renders/year_2026.mp4',
      );

      final yCache = await (db.select(db.yearCaches)
            ..where((t) => t.channelId.equals(defaultChanId) & t.year.equals(2026)))
          .getSingle();
      expect(yCache.dirty, isFalse);
      expect(yCache.outputPath, '/renders/year_2026.mp4');
    });
  });
}
