import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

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
        return linux;
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'Firebase не настроен для TargetPlatform.fuchsia.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBai-TBO0VW4Yg4tEPD2hPxxVrYFD1iRLE',
    appId: '1:254656371444:web:af3fa490da046061a09ca1',
    messagingSenderId: '254656371444',
    projectId: 'catalogbook-49117',
    authDomain: 'catalogbook-49117.firebaseapp.com',
    storageBucket: 'catalogbook-49117.firebasestorage.app',
    measurementId: 'G-HZ73X8Z49J',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDOKB3mojhdAm7Oc7jlZ2SK1Mq0nh3VYPI',
    appId: '1:254656371444:android:00cff37c4d6723bda09ca1',
    messagingSenderId: '254656371444',
    projectId: 'catalogbook-49117',
    storageBucket: 'catalogbook-49117.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBg5_1EpbC6XV34Yvm-aGT3w95e-qUaZjg',
    appId: '1:254656371444:ios:636d6a0e0fe0573ea09ca1',
    messagingSenderId: '254656371444',
    projectId: 'catalogbook-49117',
    storageBucket: 'catalogbook-49117.firebasestorage.app',
    iosBundleId: 'com.example.catalogbook',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBg5_1EpbC6XV34Yvm-aGT3w95e-qUaZjg',
    appId: '1:254656371444:ios:636d6a0e0fe0573ea09ca1',
    messagingSenderId: '254656371444',
    projectId: 'catalogbook-49117',
    storageBucket: 'catalogbook-49117.firebasestorage.app',
    iosBundleId: 'com.example.catalogbook',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBai-TBO0VW4Yg4tEPD2hPxxVrYFD1iRLE',
    appId: '1:254656371444:web:644e95b3c3547faea09ca1',
    messagingSenderId: '254656371444',
    projectId: 'catalogbook-49117',
    authDomain: 'catalogbook-49117.firebaseapp.com',
    storageBucket: 'catalogbook-49117.firebasestorage.app',
    measurementId: 'G-DY1Q5PHHNV',
  );
  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'REPLACE_WITH_FIREBASE_LINUX_API_KEY',
    appId: 'REPLACE_WITH_FIREBASE_LINUX_APP_ID',
    messagingSenderId: 'REPLACE_WITH_FIREBASE_MESSAGING_SENDER_ID',
    projectId: 'REPLACE_WITH_FIREBASE_PROJECT_ID',
  );
}
