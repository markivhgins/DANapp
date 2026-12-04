import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase configuration for Delhi Angel Network (`delhi-angel-network`).
class DefaultFirebaseOptions {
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
    apiKey: 'AIzaSyCFJ-2jWUMk2UbFRYE8rOrrKdHm4rH_GVo',
    appId: '1:155257618086:web:d49a8211fea277eb313e67',
    messagingSenderId: '155257618086',
    projectId: 'delhi-angel-network',
    authDomain: 'delhi-angel-network.firebaseapp.com',
    storageBucket: 'delhi-angel-network.firebasestorage.app',
    measurementId: 'G-C17JQ1X4PT',
  );
}
