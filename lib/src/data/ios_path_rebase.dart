import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _containerRootKey = 'lifereel.iosContainerRoot';

/// iOS moves the app sandbox (`.../Application/<UUID>/`) on every app update
/// and backup restore, so absolute paths stored in the database go stale.
///
/// When the container moved since the last launch, calls [rebase] with the
/// old and new roots, then records the new root. No-op off iOS.
Future<void> syncIosContainerRoot(
  Future<void> Function(String from, String to) rebase,
) async {
  if (!Platform.isIOS) return;
  final docs = await getApplicationDocumentsDirectory();
  final root = p.dirname(docs.path);
  final prefs = await SharedPreferences.getInstance();
  final previous = prefs.getString(_containerRootKey);
  if (previous == root) return;
  if (previous != null) {
    await rebase(previous, root);
  }
  await prefs.setString(_containerRootKey, root);
}
