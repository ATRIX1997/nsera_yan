import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Demande les droits push (APNs / Android) pour FCM — réutilisable hors [FcmLifecycle].
Future<void> requestFcmRemoteNotificationPermission() async {
  try {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  } catch (e, st) {
    debugPrint('FCM permission: $e\n$st');
  }
}
