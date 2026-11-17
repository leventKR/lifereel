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
}
