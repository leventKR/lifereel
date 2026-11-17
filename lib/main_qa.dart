// QA entry point for AI persona testing (see ../lifereel-qa).
//
// Build:  flutter build apk --profile -t lib/main_qa.dart
//
// Normal builds (`flutter run`, `flutter build apk/ios`) use lib/main.dart and
// never include this file. It only adds two things on top of the real app:
//   1. Keeps the semantics tree alive so `uiautomator dump` sees every widget.
//   2. Prints every Flutter/platform error to logcat with the `LRQA_ERROR` tag.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:lifereel/main.dart' as app;

// Held for the app's lifetime; disposing it would turn semantics off again.
// ignore: unused_element
SemanticsHandle? _semanticsHandle;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  _semanticsHandle = SemanticsBinding.instance.ensureSemantics();

  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    _report('flutter', details.exceptionAsString(), details.stack);
    previous?.call(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    _report('platform', error.toString(), stack);
    return false;
  };

  debugPrint('LRQA_START');
  app.main();
}

void _report(String kind, String message, StackTrace? stack) {
  final firstFrames = (stack?.toString() ?? '')
      .split('\n')
      .where((l) => l.trim().isNotEmpty)
      .take(6)
      .join(' | ');
  debugPrint('LRQA_ERROR [$kind] ${message.replaceAll('\n', ' ')} :: $firstFrames');
}
