import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifereel/src/data/app_database.dart';
import 'package:lifereel/src/platform/render_api.g.dart';
import 'package:lifereel/src/services/media_store.dart';
import 'package:lifereel/src/services/moment_ingest.dart';
import 'package:lifereel/src/services/plus_controller.dart';
import 'package:lifereel/src/services/seed_demo.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final renderApiProvider = Provider<RenderHostApi>((ref) => RenderHostApi());

final mediaStoreProvider = Provider<MediaStore>((ref) {
  return MediaStore(ref.watch(renderApiProvider));
});

final channelsProvider = StreamProvider<List<Channel>>((ref) {
  return ref.watch(databaseProvider).watchChannels();
});

final activeChannelIdProvider = StateProvider<int?>((ref) => null);

final resolvedChannelProvider = Provider<AsyncValue<Channel>>((ref) {
  final channels = ref.watch(channelsProvider);
  final activeId = ref.watch(activeChannelIdProvider);
  return channels.whenData((list) {
    if (list.isEmpty) {
      throw StateError('No channels');
    }
    if (activeId == null) {
      return list.first;
    }
    return list.firstWhere(
      (c) => c.id == activeId,
      orElse: () => list.first,
    );
  });
});

final momentsProvider = StreamProvider.family<List<DayMoment>, int>((ref, channelId) {
  return ref.watch(databaseProvider).watchMoments(channelId);
});

final momentsByDayProvider = Provider.family<AsyncValue<Map<String, DayMoment>>, int>(
  (ref, channelId) {
    return ref.watch(momentsProvider(channelId)).whenData((list) {
      return {for (final m in list) m.dayId: m};
    });
  },
);

typedef ChannelYear = ({int channelId, int year});

final momentsInYearProvider =
    StreamProvider.family<List<DayMoment>, ChannelYear>((ref, key) {
  return ref
      .watch(databaseProvider)
      .watchMomentsInYear(key.channelId, key.year);
});

final momentsByDayInYearProvider =
    Provider.family<AsyncValue<Map<String, DayMoment>>, ChannelYear>(
  (ref, key) {
    return ref.watch(momentsInYearProvider(key)).whenData((list) {
      return {for (final m in list) m.dayId: m};
    });
  },
);

final ingestProvider =
    StateNotifierProvider<IngestController, Map<String, IngestJob>>((ref) {
  return IngestController(
    db: ref.watch(databaseProvider),
    api: ref.watch(renderApiProvider),
    media: ref.watch(mediaStoreProvider),
  );
});

final plusProvider = StateNotifierProvider<PlusController, bool>((ref) {
  return PlusController();
});

final seedDemoProvider = Provider<SeedDemoService>((ref) {
  return SeedDemoService(
    db: ref.watch(databaseProvider),
    mediaStore: ref.watch(mediaStoreProvider),
    api: ref.watch(renderApiProvider),
  );
});

