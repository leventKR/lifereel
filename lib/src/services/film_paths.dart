import 'dart:io';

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
