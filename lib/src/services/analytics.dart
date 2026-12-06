import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:lifereel/src/services/qa_plus.dart';

/// Firebase Analytics + Crashlytics behind one switch.
///
/// Firebase reads its settings from the native config files
/// (`android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`).
/// Without them, and while [Analytics.start] has not finished, everything here
/// is a no-op, so callers never need to check. Data collection is off in debug and QA
/// builds so test sessions don't pollute the dashboards.
///
/// No advertising ID is collected (see AndroidManifest / Info.plist flags),
/// so no ATT prompt is needed on iOS.
class Analytics {
  Analytics._();

  static FirebaseAnalytics? _analytics;
  static FirebaseCrashlytics? _crashlytics;
  static final Completer<bool> _ready = Completer<bool>();

  /// Collection is enabled only in release builds that aren't QA builds.
  static bool get _collect => kReleaseMode && !qaPlusEnabled;

  /// Completes with true once Firebase is up, false when it isn't configured.
  static Future<bool> get ready => _ready.future;

  /// Starts Firebase without delaying the first frame.
  static Future<void> start() async {
    if (_ready.isCompleted) return;
    try {
      // No options: use the config file bundled with the app.
      await Firebase.initializeApp();
      final analytics = FirebaseAnalytics.instance;
      final crashlytics = FirebaseCrashlytics.instance;
      await analytics.setAnalyticsCollectionEnabled(_collect);
      await crashlytics.setCrashlyticsCollectionEnabled(_collect);

      final previousFlutter = FlutterError.onError;
      FlutterError.onError = (details) {
        crashlytics.recordFlutterFatalError(details);
        previousFlutter?.call(details);
      };
      final previousPlatform = PlatformDispatcher.instance.onError;
      PlatformDispatcher.instance.onError = (error, stack) {
        crashlytics.recordError(error, stack, fatal: true);
        return previousPlatform?.call(error, stack) ?? true;
      };

      _analytics = analytics;
      _crashlytics = crashlytics;
      _ready.complete(true);
    } catch (e) {
      if (kDebugMode) debugPrint('Firebase off: $e');
      _ready.complete(false);
    }
  }

  /// Logs an event. Parameter values must be String or num.
  static void log(String name, [Map<String, Object>? params]) {
    final analytics = _analytics;
    if (analytics == null) return;
    unawaited(
      analytics.logEvent(name: name, parameters: params).catchError((_) {}),
    );
  }

  /// Non-fatal error, e.g. a failed render; shows up in Crashlytics.
  static void recordError(Object error, StackTrace? stack, {String? reason}) {
    final crashlytics = _crashlytics;
    if (crashlytics == null) return;
    unawaited(
      crashlytics
          .recordError(error, stack, reason: reason, fatal: false)
          .catchError((_) {}),
    );
  }

  static void setUserProperty(String name, String? value) {
    final analytics = _analytics;
    if (analytics == null) return;
    unawaited(
      analytics.setUserProperty(name: name, value: value).catchError((_) {}),
    );
  }

  /// Firebase app instance ID, handed to RevenueCat so subscription events
  /// (trial start, renewal, cancellation) reach Analytics.
  static Future<String?> appInstanceId() async {
    final up = await ready.timeout(
      const Duration(seconds: 10),
      onTimeout: () => false,
    );
    if (!up) return null;
    try {
      return await _analytics?.appInstanceId;
    } catch (_) {
      return null;
    }
  }
}
