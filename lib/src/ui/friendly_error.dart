import 'package:flutter/foundation.dart';
import 'package:lifereel/l10n/app_localizations.dart';

/// Maps technical exceptions to user-facing localized messages.
/// Technical details are printed to the debug console.
String friendlyError(Object? error, AppLocalizations l10n) {
  if (error == null) return l10n.errorGeneric;

  debugPrint('LifeReel Hata Detayı: $error');

  final str = error.toString().toLowerCase();

  if (str.contains('permission') || str.contains('izin')) {
    return l10n.errorPermission;
  }
  if (str.contains('camera') || str.contains('kamera')) {
    return l10n.errorCamera;
  }
  if (str.contains('video') || str.contains('codec') || str.contains('format')) {
    return l10n.errorUnsupportedVideo;
  }
  if (str.contains('database') || str.contains('sqlite') || str.contains('db')) {
    return l10n.errorDatabase;
  }
  if (str.contains('render') || str.contains('kuyruk') || str.contains('enqueue')) {
    return l10n.errorRenderEnqueue;
  }
  if (str.contains('network') || str.contains('socket') || str.contains('connection')) {
    return l10n.errorNetwork;
  }

  return l10n.errorGeneric;
}
