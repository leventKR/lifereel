// PLACEHOLDER: `flutterfire configure` overwrites this file with the real
// project settings (and adds google-services.json / GoogleService-Info.plist).
//
//   dart pub global activate flutterfire_cli
//   flutterfire configure --project=<firebase-project-id> \
//     --platforms=android,ios \
//     --android-package-name=com.turtek.lifereel \
//     --ios-bundle-id=com.turtek.lifereel
//
// Until then Firebase stays off: Analytics and Crashlytics calls are no-ops.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    throw UnsupportedError(
      'Firebase is not configured yet. Run `flutterfire configure`.',
    );
  }
}
