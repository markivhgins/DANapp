import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

const String _firebaseApiKey = String.fromEnvironment('FIREBASE_API_KEY');

/// Firebase configuration for Delhi Angel Network (`delhi-angel-network`).
/// Pass `--dart-define=FIREBASE_API_KEY=...` or `--dart-define-from-file=firebase_env.json`.
class DefaultFirebaseOptions {
  static bool get isConfigured => _firebaseApiKey.isNotEmpty;

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return web; // Replace with Android-specific options when google-services.json is added
      case TargetPlatform.iOS:
        return web;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: _firebaseApiKey,
    appId: '1:155257618086:web:d49a8211fea277eb313e67',
    messagingSenderId: '155257618086',
    projectId: 'delhi-angel-network',
    authDomain: 'delhi-angel-network.firebaseapp.com',
    storageBucket: 'delhi-angel-network.firebasestorage.app',
    measurementId: 'G-C17JQ1X4PT',
  );
}
