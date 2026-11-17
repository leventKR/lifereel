import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lifereel/src/data/app_database.dart';

/// Max decode width matching [MediaStore.extractThumbnail] maxWidth.
const int kThumbMaxDecodeWidth = 180;

/// Cell content width used by [MonthGrid] for a given list/page [width].
double monthCellWidth(double width) => (width - 32) / 7 - 6;

/// Shared image provider so [DayCell] and precache hit the same cache key.
ImageProvider thumbImageProvider(
  String path, {
  required double cellWidth,
  required double dpr,
}) {
  final cacheWidth =
      (cellWidth * dpr).round().clamp(48, kThumbMaxDecodeWidth);
  return ResizeImage(
    FileImage(File(path)),
    width: cacheWidth,
  );
}

/// Precache every filled day thumbnail in [month].
Future<void> precacheMonthThumbs(
  BuildContext context,
  DateTime month,
  Map<String, DayMoment> moments, {
  required double cellWidth,
}) {
  final dpr = MediaQuery.devicePixelRatioOf(context);
  final prefix =
      '${month.year.toString().padLeft(4, '0')}-'
      '${month.month.toString().padLeft(2, '0')}-';
  final futures = <Future<void>>[];
  for (final entry in moments.entries) {
    if (!entry.key.startsWith(prefix)) continue;
    final path = entry.value.thumbPath;
    if (path == null || path.isEmpty) continue;
    futures.add(
      precacheImage(
        thumbImageProvider(path, cellWidth: cellWidth, dpr: dpr),
        context,
      ),
    );
  }
  return Future.wait(futures);
}
