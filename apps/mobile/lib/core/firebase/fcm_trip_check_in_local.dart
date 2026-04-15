import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../notifications/local_notifications_service.dart';

/// Données serveur : `type=trip_check_in`, `tripId` (string).
Future<void> showTripCheckInLocalNotificationIfNeeded(RemoteMessage message) async {
  if (message.data['type'] != 'trip_check_in') {
    return;
  }
  final tripId = message.data['tripId'] ?? '';
  final title = message.notification?.title ?? "N'Sera";
  final body = message.notification?.body ?? 'Êtes-vous bien arrivé ?';
  try {
    await LocalNotificationsService.instance.showSafetyCheckInPrompt(
      tripId: tripId.isEmpty ? 'trip_check_in' : tripId,
      title: title,
      body: body,
    );
  } catch (e, st) {
    debugPrint('showTripCheckInLocalNotificationIfNeeded: $e\n$st');
  }
}
