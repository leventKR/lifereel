import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:lifereel/l10n/app_localizations.dart';
import 'package:lifereel/src/data/app_database.dart';
import 'package:lifereel/src/platform/render_api.g.dart';
import 'package:lifereel/src/services/media_store.dart';
import 'package:lifereel/src/ui/tr_dates.dart';

/// Seeds ~12 scattered days in the current year so the calendar has thumbnails.
class SeedDemoService {
  SeedDemoService({
    required this.db,
    required this.mediaStore,
    required this.api,
  });

  final AppDatabase db;
  final MediaStore mediaStore;
  final RenderHostApi api;

  Future<String> seedSparseYear({
    required Locale locale,
    void Function(String)? onProgress,
  }) async {
    final l10n = lookupAppLocalizations(locale);
    final channel = await db.defaultChannel();
    onProgress?.call(l10n.seedInputsPreparing);
    final inputs = await api.preparePocInputs();

    final now = DateTime.now();
    final year = now.year;
    final days = <DateTime>[
      for (var m = 1; m <= 12; m++) DateTime(year, m, (m * 2).clamp(1, 28)),
      now.subtract(const Duration(days: 1)),
      now.subtract(const Duration(days: 3)),
      now,
    ];
    final unique = <String, DateTime>{};
    for (final d in days) {
      unique[_dayId(d)] = d;
    }

    var previousEffectId = -1;
    var i = 0;
    for (final entry in unique.entries) {
      i++;
      final dayId = entry.key;
      final date = entry.value;
      final isPhoto = i % 3 == 0;
      onProgress?.call(l10n.seedNormalizeProgress(i, unique.length, dayId));

      final clipPath = await mediaStore.clipPathFor(
        channelId: channel.id,
        dayId: dayId,
      );
      final thumbPath = await mediaStore.thumbPathFor(
        channelId: channel.id,
        dayId: dayId,
      );

      final startMs = isPhoto ? 0 : (i % 4) * 1000;
      final result = await api.normalize(
        NormalizeRequest(
          inputPath: isPhoto
              ? inputs.photoPaths[i % inputs.photoPaths.length]
              : inputs.videoPath,
          outputPath: clipPath,
          isPhoto: isPhoto,
          startMs: startMs,
          dayId: dayId,
          previousEffectId: previousEffectId < 0 ? null : previousEffectId,
          dateLabel: formatDayShort(date, locale),
        ),
      );
      previousEffectId = result.effectId;

      await mediaStore.extractThumbnail(
        clipPath: result.outputPath,
        outputPath: thumbPath,
      );

      await db.upsertMoment(
        DayMomentsCompanion.insert(
          channelId: channel.id,
          dayId: dayId,
          sourceUri: Value(
            isPhoto ? inputs.photoPaths.first : inputs.videoPath,
          ),
          sourceKind: isPhoto ? 'photo' : 'video',
          startMs: Value(startMs),
          effectId: result.effectId,
          clipPath: result.outputPath,
          thumbPath: thumbPath,
          codecFingerprint: Value(result.fingerprint.csd0Hash),
        ),
      );
    }

    return l10n.seedCompletedDays(unique.length);
  }

  static String _dayId(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
