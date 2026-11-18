import 'dart:io';

import 'package:lifereel/src/platform/render_api.g.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class MediaStore {
  MediaStore(this._api);

  final RenderHostApi _api;

  Future<Directory> clipsDir() async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(root.path, 'clips'));
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return dir;
  }

  Future<Directory> thumbsDir() async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(root.path, 'thumbs'));
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return dir;
  }

  Future<String> clipPathFor({
    required int channelId,
    required String dayId,
  }) async {
    final dir = await clipsDir();
    return p.join(dir.path, 'c${channelId}_$dayId.mp4');
  }

  Future<String> thumbPathFor({
    required int channelId,
    required String dayId,
  }) async {
    final dir = await thumbsDir();
    return p.join(dir.path, 'c${channelId}_$dayId.jpg');
  }

  Future<File> stageSource(String sourcePath, String fileName) async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(root.path, 'staging'));
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    final dest = File(p.join(dir.path, fileName));
    await File(sourcePath).copy(dest.path);
    return dest;
  }

  Future<ThumbnailResult> extractThumbnail({
    required String clipPath,
    required String outputPath,
  }) {
    return _api.extractThumbnail(
      ThumbnailRequest(
        clipPath: clipPath,
        outputPath: outputPath,
        maxWidth: 180,
        maxHeight: 320,
        quality: 72,
      ),
    );
  }

  /// Evenly spaced preview frames for the trim timeline, written to the
  /// temp folder. Frames that fail are skipped, so the list may be shorter
  /// than [count] (or empty).
  Future<List<String>> extractFrames({
    required String clipPath,
    required int durationMs,
    int count = 8,
  }) async {
    if (durationMs <= 0 || count <= 0) return const [];
    final tmp = await getTemporaryDirectory();
    final dir = Directory(p.join(tmp.path, 'timeline_frames'));
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    dir.createSync(recursive: true);
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final paths = <String>[];
    for (var i = 0; i < count; i++) {
      // Sample the middle of each slot so the first and last are not black.
      final atMs = ((i + 0.5) * durationMs / count).round();
      try {
        final result = await _api.extractThumbnail(
          ThumbnailRequest(
            clipPath: clipPath,
            outputPath: p.join(dir.path, 'f${stamp}_$i.jpg'),
            maxWidth: 160,
            maxHeight: 160,
            quality: 70,
            atMs: atMs,
          ),
        );
        paths.add(result.outputPath);
      } catch (_) {}
    }
    return paths;
  }
}
