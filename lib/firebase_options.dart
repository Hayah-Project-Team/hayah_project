import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase project configuration for the registered HAYAH apps.
/// These identifiers are public client configuration values, not credentials.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'HAYAH Firebase options are not configured for this platform.',
        );
    }
  }

  /// Firebase options for the HAYAH Web app registered in Firebase Console.
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAdWKJu0tqqEDia7w8MnE8_MG9OYIsuKfE',
    appId: '1:888573180125:web:0c273ad6418ea1c20d0334',
    messagingSenderId: '888573180125',
    projectId: 'hayah-5a54b',
    authDomain: 'hayah-5a54b.firebaseapp.com',
    storageBucket: 'hayah-5a54b.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBgzEBVMg21HJqljx-JGmm7_BtiuGUET6I',
    appId: '1:888573180125:android:a143c85c19a19f8f0d0334',
    messagingSenderId: '888573180125',
    projectId: 'hayah-5a54b',
    storageBucket: 'hayah-5a54b.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDY-w47smSLVGIv8kE9F86yBqsLaCAuv_k',
    appId: '1:888573180125:ios:4001a85b7cb5c8650d0334',
    messagingSenderId: '888573180125',
    projectId: 'hayah-5a54b',
    storageBucket: 'hayah-5a54b.firebasestorage.app',
    iosBundleId: 'com.example.hayahProject',
  );
}
