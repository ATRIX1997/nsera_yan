import 'package:flutter/foundation.dart';
import 'package:native_geofence/native_geofence.dart';

import '../notifications/local_notifications_service.dart';

/// Initialise géolocalisation native (géofence) + canaux notification.
///
/// Échoue silencieusement sur plateformes non mobiles ou en environnement de test.
Future<void> bootstrapLocationStack() async {
  if (kIsWeb) {
    return;
  }
  try {
    await LocalNotificationsService.instance.ensureInitialized();
    await NativeGeofenceManager.instance.initialize();
  } catch (e, st) {
    debugPrint('bootstrapLocationStack ignoré: $e\n$st');
  }
}
