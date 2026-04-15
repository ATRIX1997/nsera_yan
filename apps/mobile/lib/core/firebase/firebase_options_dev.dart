// ignore_for_file: lines_longer_than_80_chars
//
// OPTIONS PLACEHOLDER — ne pointent vers aucun projet Firebase réel.
// Pour un projet réel : `dart pub global activate flutterfire_cli` puis
// `flutterfire configure` (génère en général `lib/firebase_options.dart`).
// Ne commitez pas google-services.json / GoogleService-Info.plist (voir docs/FIREBASE.md).

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Mis à `true` dans [main] après [bootstrapFirebaseCoreAndMessaging].
bool firebaseMessagingReady = false;

class DefaultFirebaseOptions {
  /// `true` tant que [android]/[ios] utilisent les clés factices du dépôt.
  /// Dans ce cas on n’enregistre pas [FirebaseMessaging.onBackgroundMessage] : un 2ᵉ moteur Flutter
  /// + options Dart incohérentes avec `google-services.json` réel provoquent souvent fermeture / OOM sur émulateur.
  static bool get isDartConfigPlaceholder =>
      android.apiKey.contains('PLACEHOLDER') || ios.apiKey.contains('PLACEHOLDER');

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
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'PLACEHOLDER_ANDROID_API_KEY',
    appId: '1:111111111111:android:0000000000000000000000',
    messagingSenderId: '111111111111',
    projectId: 'nsera-dev-placeholder',
    storageBucket: 'nsera-dev-placeholder.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'PLACEHOLDER_IOS_API_KEY',
    appId: '1:111111111111:ios:0000000000000000000000',
    messagingSenderId: '111111111111',
    projectId: 'nsera-dev-placeholder',
    storageBucket: 'nsera-dev-placeholder.appspot.com',
    iosBundleId: 'com.nsera.nseraMobile',
  );

  static const FirebaseOptions macos = ios;

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'PLACEHOLDER_WEB_API_KEY',
    appId: '1:111111111111:web:0000000000000000000000',
    messagingSenderId: '111111111111',
    projectId: 'nsera-dev-placeholder',
    authDomain: 'nsera-dev-placeholder.firebaseapp.com',
    storageBucket: 'nsera-dev-placeholder.appspot.com',
  );
}
