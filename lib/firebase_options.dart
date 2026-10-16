import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Public Firebase client configuration for the MyShelf web app.
/// Configure native platforms with FlutterFire before targeting them.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    throw UnsupportedError(
      'Firebase is configured for web only. Run flutterfire configure for native platforms.',
    );
  }

  static const web = FirebaseOptions(
    apiKey: 'AIzaSyD9sK03wkVKMnp-eJLEZ_6k7Bo5R4m8Xzo',
    authDomain: 'myshelf-e4906.firebaseapp.com',
    projectId: 'myshelf-e4906',
    storageBucket: 'myshelf-e4906.firebasestorage.app',
    messagingSenderId: '412569402570',
    appId: '1:412569402570:web:1b7374c978905c110f4833',
    measurementId: 'G-3KFPCT7XWE',
  );
}
