import 'dart:io';

import 'package:lifereel/src/platform/render_api.g.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Where rendered films live.
///
/// Android: app-specific Movies dir (falls back to Documents).
/// iOS: Documents — `getExternalStorageDirectories` is Android-only and throws
/// `UnsupportedError` on iOS.
Future<String> lifereelFilmPath(String fileName) async {
  Directory? root;
  if (Platform.isAndroid) {
    final dirs = await getExternalStorageDirectories(
      type: StorageDirectory.movies,
    );
    if (dirs != null && dirs.isNotEmpty) root = dirs.first;
  }
  root ??= await getApplicationDocumentsDirectory();
  final dir = Directory(p.join(root.path, 'lifereel'));
  if (!dir.existsSync()) dir.createSync(recursive: true);
  return p.join(dir.path, fileName);
}

/// The file to play for a rendered film.
///
/// Prefers the playback path from the render status. When the status is gone
/// (iOS keeps it in memory only, so it is `idle` after the app restarts) it
/// falls back to what the last render left on disk, in the order the render
/// produces them: watermarked (free) → with music → the dry remux. The engine
/// deletes stale `_wm` / `_music` files on every render, so whichever exists
/// belongs to the latest film.
String resolveFilmPlayback(String dry, MonthRenderStatus? status) {
  final playback = status?.playbackPath ?? '';
  if (playback.isNotEmpty && File(playback).existsSync()) return playback;
  final dir = p.dirname(dry);
  final base = p.basenameWithoutExtension(dry);
  for (final suffix in const ['_wm', '_music']) {
    final candidate = p.join(dir, '$base$suffix.mp4');
    if (File(candidate).existsSync()) return candidate;
  }
  return dry;
}
