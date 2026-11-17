import 'package:drift/drift.dart';

/// A viewing channel (own color, own calendar of moments).
class Channels extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 64)();
  IntColumn get colorArgb => integer()();
  TextColumn get avatarPath => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// One normalized day moment on a channel (1s lego clip).
class DayMoments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get channelId => integer().references(Channels, #id)();

  /// Local calendar day as `yyyy-MM-dd`.
  TextColumn get dayId => text().withLength(min: 10, max: 10)();

  TextColumn get sourceUri => text().nullable()();
  TextColumn get sourceKind => text()(); // photo | video
  IntColumn get startMs => integer().withDefault(const Constant(0))();
  IntColumn get effectId => integer()();
  TextColumn get clipPath => text()();
  TextColumn get thumbPath => text()();
  TextColumn get codecFingerprint => text().nullable()();

  /// Clip length in ms (Plus: 1000, 1200, 1500, 2000, 2500). Older rows are 1 s.
  IntColumn get durationMs => integer().withDefault(const Constant(1000))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {channelId, dayId},
      ];
}

/// Junction: a moment can appear on multiple channels (copies share clip/thumb paths).
class ChannelMomentLinks extends Table {
  IntColumn get channelId => integer().references(Channels, #id)();
  IntColumn get momentId => integer().references(DayMoments, #id)();

  @override
  Set<Column> get primaryKey => {channelId, momentId};
}

/// Cached monthly film; dirty when any day in the month changes.
class MonthCaches extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get channelId => integer().references(Channels, #id)();

  /// `yyyy-MM`
  TextColumn get yearMonth => text().withLength(min: 7, max: 7)();
  TextColumn get outputPath => text().nullable()();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();
  DateTimeColumn get renderedAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {channelId, yearMonth},
      ];
}

/// Cached yearly film, a remux of that year's monthly films.
class YearCaches extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get channelId => integer().references(Channels, #id)();
  IntColumn get year => integer()();
  TextColumn get outputPath => text().nullable()();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();
  DateTimeColumn get renderedAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {channelId, year},
      ];
}
