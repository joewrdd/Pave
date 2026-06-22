// PLACEHOLDER — Firebase has not been configured for this project.
//
// To enable Firebase:
//   1. Install the FlutterFire CLI: `dart pub global activate flutterfire_cli`
//   2. Login: `firebase login`
//   3. Run: `flutterfire configure --project=<your-firebase-project-id>`
//
// FlutterFire will overwrite this file with real platform-specific options.
// See SETUP.md for the full walkthrough.
//
// If you do not need Firebase, remove the `Firebase.initializeApp()` call
// from `lib/main.dart` and remove `firebase_core` from `pubspec.yaml`.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

  static FirebaseOptions get currentPlatform {
    throw UnsupportedError(
      'Firebase has not been configured for this project. '
      'Run `flutterfire configure` to generate this file. See SETUP.md.',
    );
  }
}
