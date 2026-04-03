/// Firebase Options for Admin Panel
/// Generate with: flutterfire configure
library;

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default Firebase configuration options for the admin panel
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        throw UnsupportedError(
          'Admin panel is web-only. Use Flutter Web.',
        );
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'Admin panel is web-only. Use Flutter Web.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'Admin panel is web-only. Use Flutter Web.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'Admin panel is web-only. Use Flutter Web.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'Admin panel is web-only. Use Flutter Web.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  /// Web Firebase configuration
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAz0TM6SY9UInc44uTGJDd3BzzRPBhf3Mo',
    appId: '1:677637655652:web:991f7c7991490f9627e371',
    messagingSenderId: '677637655652',
    projectId: 'shopistr-519cd',
    authDomain: 'shopistr-519cd.firebaseapp.com',
    storageBucket: 'shopistr-519cd.firebasestorage.app',
    measurementId: 'G-Y9NPSGSQKB',
  );
}
