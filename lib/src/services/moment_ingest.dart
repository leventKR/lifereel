import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifereel/l10n/app_localizations.dart';
import 'package:lifereel/src/data/app_database.dart';
import 'package:lifereel/src/platform/render_api.g.dart';
import 'package:lifereel/src/services/analytics.dart';
import 'package:lifereel/src/services/clip_durations.dart';
import 'package:lifereel/src/services/media_store.dart';
import 'package:lifereel/src/ui/tr_dates.dart';

class IngestJob {
  const IngestJob({
    required this.dayId,
    required this.message,
    required this.running,
  });

  final String dayId;
  final String message;
  final bool running;
}

class IngestController extends StateNotifier<Map<String, IngestJob>> {
  IngestController({
    required this.db,
    required this.api,
    required this.media,
  }) : super(const {});

  final AppDatabase db;
  final RenderHostApi api;
  final MediaStore media;

  bool isRunning(String dayId) => state[dayId]?.running ?? false;

  /// Photos share one clip of [durationMs]. Video uses [startMs] as the window start.
  Future<void> enqueue({
    required int channelId,
    required DateTime day,
    required bool isPhoto,
    required List<String> sourcePaths,
    required int startMs,
    required Locale locale,
    int durationMs = ClipDurations.defaultMs,
  }) async {
    if (sourcePaths.isEmpty) return;
    final l10n = lookupAppLocalizations(locale);
    final dayId = dayIdOf(day);
    if (isRunning(dayId)) return;

    state = {
      ...state,
      dayId: IngestJob(dayId: dayId, message: l10n.seedInputsPreparing, running: true),
    };

    final staged = <File>[];
    try {
      for (var i = 0; i < sourcePaths.length; i++) {
        final ext = _ext(sourcePaths[i]);
        staged.add(await media.stageSource(sourcePaths[i], '${dayId}_$i$ext'));
      }

      final clipPath = await media.clipPathFor(channelId: channelId, dayId: dayId);
      final thumbPath = await media.thumbPathFor(channelId: channelId, dayId: dayId);
      final previous = await db.effectOnPreviousDay(channelId, dayId);
      final result = await api.normalize(
        NormalizeRequest(
          inputPath: staged.first.path,
          outputPath: clipPath,
          isPhoto: isPhoto,
          startMs: startMs,
          dayId: dayId,
          previousEffectId: previous,
          dateLabel: formatDayShort(day, locale),
          extraPhotoPaths: isPhoto && staged.length > 1
              ? staged.skip(1).map((f) => f.path).toList()
              : null,
          durationMs: durationMs,
        ),
      );
      await media.extractThumbnail(
        clipPath: result.outputPath,
        outputPath: thumbPath,
      );
      await db.upsertMoment(
        DayMomentsCompanion.insert(
          channelId: channelId,
          dayId: dayId,
          sourceUri: Value(sourcePaths.first),
          sourceKind: isPhoto ? 'photo' : 'video',
          startMs: Value(startMs),
          effectId: result.effectId,
          clipPath: result.outputPath,
          thumbPath: thumbPath,
          codecFingerprint: Value(result.fingerprint.csd0Hash),
          durationMs: Value(durationMs),
        ),
      );
      final next = Map<String, IngestJob>.from(state)..remove(dayId);
      state = next;
      Analytics.log('moment_added', {
        'kind': isPhoto ? 'photo' : 'video',
        'photos': isPhoto ? sourcePaths.length : 0,
      });
    } catch (e, stack) {
      Analytics.recordError(e, stack, reason: 'moment_ingest');
      state = {
        ...state,
        dayId: IngestJob(
          dayId: dayId,
          message: l10n.pocError('$e'),
          running: false,
        ),
      };
    } finally {
      for (final file in staged) {
        if (file.existsSync()) {
          file.deleteSync();
        }
      }
    }
  }

  void dismiss(String dayId) {
    if (state[dayId]?.running ?? false) return;
    final next = Map<String, IngestJob>.from(state)..remove(dayId);
    state = next;
  }
}

String dayIdOf(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

String _ext(String path) {
  final dot = path.lastIndexOf('.');
  if (dot < 0 || dot < path.length - 6) return '';
  return path.substring(dot);
}
