import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'fcm_background_handler.dart';
import 'firebase_options_dev.dart';

/// Initialise Firebase + enregistre le handler FCM arrière-plan.
/// Retourne `false` si la configuration est invalide (placeholders / fichiers natifs absents).
Future<bool> bootstrapFirebaseCoreAndMessaging() async {
  if (kIsWeb) {
    debugPrint('FCM: web non pris en charge dans ce MVP.');
    return false;
  }
  try {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    } on FirebaseException catch (e) {
      // Souvent : app déjà créée côté natif (google-services) alors que [Firebase.apps] n’est pas encore à jour côté Dart.
      if (e.code != 'duplicate-app') {
        rethrow;
      }
    }
    if (DefaultFirebaseOptions.isDartConfigPlaceholder) {
      debugPrint(
        'FCM: handler arrière-plan non enregistré (firebase_options dev = placeholders). '
        'Lancez `flutterfire configure` pour aligner Dart et natif, puis les notifications en tâche de fond.',
      );
    } else {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    }
    firebaseMessagingReady = true;
    return true;
  } catch (e, st) {
    debugPrint(
      'Firebase non initialisé (normal en dev sans projet réel / sans google-services). '
      '$e\n$st',
    );
    firebaseMessagingReady = false;
    return false;
  }
}
