/// Firebase Options - Platform-specific configuration
/// Project: shopistr-519cd
library;

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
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
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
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

  /// Android Firebase configuration
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA5Y1rRqiWFl-3QvbntmQLqfBGOXvZldD0',
    appId: '1:677637655652:android:e1b21b937108dcfb27e371',
    messagingSenderId: '677637655652',
    projectId: 'shopistr-519cd',
    storageBucket: 'shopistr-519cd.firebasestorage.app',
  );

  /// iOS Firebase configuration
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBpirb_DC2K0iRI7jooQfdGfjrQoaSHLLs',
    appId: '1:677637655652:ios:265688d1466907c627e371',
    messagingSenderId: '677637655652',
    projectId: 'shopistr-519cd',
    storageBucket: 'shopistr-519cd.firebasestorage.app',
    iosBundleId: 'com.shopistr.app',
  );

  /// macOS Firebase configuration (shares iOS app registration)
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBpirb_DC2K0iRI7jooQfdGfjrQoaSHLLs',
    appId: '1:677637655652:ios:265688d1466907c627e371',
    messagingSenderId: '677637655652',
    projectId: 'shopistr-519cd',
    storageBucket: 'shopistr-519cd.firebasestorage.app',
    iosBundleId: 'com.shopistr.app',
  );

  /// Windows Firebase configuration
  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAz0TM6SY9UInc44uTGJDd3BzzRPBhf3Mo',
    appId: '1:677637655652:web:991f7c7991490f9627e371',
    messagingSenderId: '677637655652',
    projectId: 'shopistr-519cd',
    storageBucket: 'shopistr-519cd.firebasestorage.app',
  );
}
