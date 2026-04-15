import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Notifications locales (MVP arrivée destination). Initialisable depuis l’isolate géofence.
class LocalNotificationsService {
  LocalNotificationsService._();

  static final LocalNotificationsService instance = LocalNotificationsService._();

  /// Assigné depuis [NseraApp] : tap sur notification sécurité (`payload` = `tripId` UUID).
  static void Function(String payload)? onSafetyCheckInNotificationTap;

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static void _dispatchNotificationResponse(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) {
      return;
    }
    onSafetyCheckInNotificationTap?.call(payload);
  }

  Future<void> ensureInitialized() async {
    if (_initialized) {
      return;
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        macOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: _dispatchNotificationResponse,
    );
    _initialized = true;
  }

  /// Ouverture app via tap sur une notification locale (cold start).
  Future<NotificationAppLaunchDetails?> getNotificationAppLaunchDetails() async {
    await ensureInitialized();
    return _plugin.getNotificationAppLaunchDetails();
  }

  /// Id stable par trajet (reste dans les limites int 32 pour `show`).
  int notificationIdForTrip(String tripId) => tripId.hashCode & 0x7fffffff;

  Future<void> showDestinationArrival({
    required String tripId,
    required String title,
    required String body,
  }) async {
    await ensureInitialized();
    const androidDetails = AndroidNotificationDetails(
      'nsera_destination',
      'Arrivée destination',
      channelDescription:
          'Détection d’entrée dans la zone autour du favori (géofence MVP).',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
    try {
      await _plugin.show(
        id: notificationIdForTrip(tripId),
        title: title,
        body: body,
        notificationDetails: details,
      );
    } catch (e, st) {
      debugPrint('LocalNotificationsService.showDestinationArrival: $e $st');
    }
  }

  /// Push safety / timer serveur (`trip_check_in`).
  Future<void> showSafetyCheckInPrompt({
    required String tripId,
    required String title,
    required String body,
  }) async {
    await ensureInitialized();
    const androidDetails = AndroidNotificationDetails(
      'nsera_safety',
      'Sécurité trajet',
      channelDescription:
          'Rappels et contrôles de sécurité (ex. confirmation d’arrivée).',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
    try {
      await _plugin.show(
        id: notificationIdForTrip('safety_$tripId'),
        title: title,
        body: body,
        notificationDetails: details,
        payload: tripId,
      );
    } catch (e, st) {
      debugPrint('LocalNotificationsService.showSafetyCheckInPrompt: $e $st');
    }
  }
}
