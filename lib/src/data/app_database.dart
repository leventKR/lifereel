import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:lifereel/src/data/ios_path_rebase.dart';
import 'package:lifereel/src/data/tables.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Channels, DayMoments, ChannelMomentLinks, MonthCaches, YearCaches],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await into(channels).insert(
            ChannelsCompanion.insert(
              name: 'My Life',
              colorArgb: 0xFFE8D5A3,
            ),
          );
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(yearCaches);
          }
          if (from < 3) {
            await m.addColumn(channels, channels.avatarPath);
          }
          if (from < 4) {
            await m.addColumn(dayMoments, dayMoments.durationMs);
          }
        },
        beforeOpen: (details) => syncIosContainerRoot(rebasePathPrefix),
      );

  /// Rewrites stored absolute file paths after the iOS sandbox moved.
  Future<void> rebasePathPrefix(String from, String to) async {
    const columns = <String, List<String>>{
      'day_moments': ['clip_path', 'thumb_path', 'source_uri'],
      'channels': ['avatar_path'],
      'month_caches': ['output_path'],
      'year_caches': ['output_path'],
    };
    await transaction(() async {
      for (final entry in columns.entries) {
        for (final column in entry.value) {
          await customStatement(
            'UPDATE ${entry.key} SET $column = REPLACE($column, ?, ?) '
            'WHERE $column IS NOT NULL',
            [from, to],
          );
        }
      }
    });
  }

  static QueryExecutor _open() {
    return driftDatabase(
      name: 'lifereel.db',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationDocumentsDirectory,
      ),
    );
  }

  Future<int> createChannel({
    required String name,
    required int colorArgb,
    String? avatarPath,
  }) {
    return into(channels).insert(
      ChannelsCompanion.insert(
        name: name.trim(),
        colorArgb: colorArgb,
        avatarPath: Value(avatarPath),
      ),
    );
  }

  Future<bool> updateChannel({
    required int id,
    String? name,
    int? colorArgb,
    Value<String?> avatarPath = const Value.absent(),
  }) async {
    final companion = ChannelsCompanion(
      name: name != null ? Value(name.trim()) : const Value.absent(),
      colorArgb: colorArgb != null ? Value(colorArgb) : const Value.absent(),
      avatarPath: avatarPath,
    );
    final count = await (update(channels)..where((t) => t.id.equals(id))).write(companion);
    return count > 0;
  }

  Future<bool> deleteChannel(int id) async {
    final all = await select(channels).get();
    if (all.length <= 1) return false;
    await (delete(channelMomentLinks)..where((t) => t.channelId.equals(id)))
        .go();
    await (delete(monthCaches)..where((t) => t.channelId.equals(id))).go();
    await (delete(yearCaches)..where((t) => t.channelId.equals(id))).go();
    await (delete(dayMoments)..where((t) => t.channelId.equals(id))).go();
    await (delete(channels)..where((t) => t.id.equals(id))).go();
    return true;
  }

  Future<Channel> defaultChannel() async {
    return (select(channels)..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .getSingle();
  }

  Future<Map<String, DayMoment>> momentsForChannel(int channelId) async {
    final rows = await (select(dayMoments)
          ..where((t) => t.channelId.equals(channelId)))
        .get();
    return {for (final row in rows) row.dayId: row};
  }

  Future<List<DayMoment>> momentsInMonth({
    required int channelId,
    required String yearMonth,
  }) {
    return (select(dayMoments)
          ..where(
            (t) =>
                t.channelId.equals(channelId) & t.dayId.like('$yearMonth-%'),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.dayId)]))
        .get();
  }

  Future<int?> effectOnPreviousDay(int channelId, String dayId) async {
    final parts = dayId.split('-');
    if (parts.length != 3) return null;
    final date = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    ).subtract(const Duration(days: 1));
    final prev =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    final row = await (select(dayMoments)
          ..where(
            (t) => t.channelId.equals(channelId) & t.dayId.equals(prev),
          ))
          .getSingleOrNull();
    return row?.effectId;
  }

  Future<void> upsertMoment(DayMomentsCompanion entry) async {
    final existing = await (select(dayMoments)
          ..where(
            (t) =>
                t.channelId.equals(entry.channelId.value) &
                t.dayId.equals(entry.dayId.value),
          ))
          .getSingleOrNull();

    if (existing == null) {
      final id = await into(dayMoments).insert(entry);
      await into(channelMomentLinks).insert(
        ChannelMomentLinksCompanion.insert(
          channelId: entry.channelId.value,
          momentId: id,
        ),
      );
    } else {
      await (update(dayMoments)..where((t) => t.id.equals(existing.id)))
          .write(entry);
    }

    final yearMonth = entry.dayId.value.substring(0, 7);
    await markMonthDirty(entry.channelId.value, yearMonth);
  }

  /// Removes the day row and its link. Returned paths are safe to delete
  /// because no remaining moment still points at them.
  Future<({String? clipPath, String? thumbPath})> deleteMoment(int id) async {
    final row = await (select(dayMoments)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (row == null) return (clipPath: null, thumbPath: null);

    await (delete(channelMomentLinks)..where((t) => t.momentId.equals(id)))
        .go();
    await (delete(dayMoments)..where((t) => t.id.equals(id))).go();
    await markMonthDirty(row.channelId, row.dayId.substring(0, 7));

    final clipLeft = await (select(dayMoments)
          ..where((t) => t.clipPath.equals(row.clipPath)))
        .get();
    final thumbLeft = await (select(dayMoments)
          ..where((t) => t.thumbPath.equals(row.thumbPath)))
        .get();
    return (
      clipPath: clipLeft.isEmpty ? row.clipPath : null,
      thumbPath: thumbLeft.isEmpty ? row.thumbPath : null,
    );
  }

  Future<void> markYearDirty(int channelId, int year) async {
    final row = await (select(yearCaches)
          ..where(
            (t) => t.channelId.equals(channelId) & t.year.equals(year),
          ))
          .getSingleOrNull();
    if (row == null) {
      await into(yearCaches).insert(
        YearCachesCompanion.insert(
          channelId: channelId,
          year: year,
          dirty: const Value(true),
        ),
      );
    } else {
      await (update(yearCaches)..where((t) => t.id.equals(row.id))).write(
        const YearCachesCompanion(dirty: Value(true)),
      );
    }
  }

  Future<void> markMonthDirty(int channelId, String yearMonth) async {
    final row = await (select(monthCaches)
          ..where(
            (t) =>
                t.channelId.equals(channelId) & t.yearMonth.equals(yearMonth),
          ))
          .getSingleOrNull();
    if (row == null) {
      await into(monthCaches).insert(
        MonthCachesCompanion.insert(
          channelId: channelId,
          yearMonth: yearMonth,
          dirty: const Value(true),
        ),
      );
    } else {
      await (update(monthCaches)..where((t) => t.id.equals(row.id))).write(
        const MonthCachesCompanion(dirty: Value(true)),
      );
    }
    final year = int.tryParse(yearMonth.substring(0, 4));
    if (year != null) {
      await markYearDirty(channelId, year);
    }
  }

  Future<List<MonthCache>> cachesInYear(int channelId, int year) {
    return (select(monthCaches)
          ..where(
            (t) =>
                t.channelId.equals(channelId) &
                t.yearMonth.like('$year-%'),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.yearMonth)]))
        .get();
  }

  Future<MonthCache?> monthCache(int channelId, String yearMonth) {
    return (select(monthCaches)
          ..where(
            (t) =>
                t.channelId.equals(channelId) & t.yearMonth.equals(yearMonth),
          ))
          .getSingleOrNull();
  }

  Future<void> saveMonthRender({
    required int channelId,
    required String yearMonth,
    required String outputPath,
  }) async {
    final existing = await monthCache(channelId, yearMonth);
    final companion = MonthCachesCompanion(
      channelId: Value(channelId),
      yearMonth: Value(yearMonth),
      outputPath: Value(outputPath),
      dirty: const Value(false),
      renderedAt: Value(DateTime.now()),
    );
    if (existing == null) {
      await into(monthCaches).insert(companion);
    } else {
      await (update(monthCaches)..where((t) => t.id.equals(existing.id)))
          .write(companion);
    }
    final year = int.tryParse(yearMonth.substring(0, 4));
    if (year != null) {
      await markYearDirty(channelId, year);
    }
  }

  Future<void> saveYearRender({
    required int channelId,
    required int year,
    required String outputPath,
  }) async {
    final existing = await (select(yearCaches)
          ..where(
            (t) => t.channelId.equals(channelId) & t.year.equals(year),
          ))
          .getSingleOrNull();
    final companion = YearCachesCompanion(
      channelId: Value(channelId),
      year: Value(year),
      outputPath: Value(outputPath),
      dirty: const Value(false),
      renderedAt: Value(DateTime.now()),
    );
    if (existing == null) {
      await into(yearCaches).insert(companion);
    } else {
      await (update(yearCaches)..where((t) => t.id.equals(existing.id)))
          .write(companion);
    }
  }

  Stream<List<Channel>> watchChannels() => select(channels).watch();

  Stream<List<DayMoment>> watchMoments(int channelId) {
    return (select(dayMoments)..where((t) => t.channelId.equals(channelId)))
        .watch();
  }

  Stream<List<DayMoment>> watchMomentsInYear(int channelId, int year) {
    return (select(dayMoments)
          ..where(
            (t) =>
                t.channelId.equals(channelId) & t.dayId.like('$year-%'),
          ))
        .watch();
  }
}
