import 'dart:developer' as developer;
import 'dart:ui' show IsolateNameServer;

import 'package:native_geofence/native_geofence.dart';

import '../notifications/local_notifications_service.dart';
import 'geofence_constants.dart';

/// Callback invoqué par le moteur natif (souvent hors isolate UI).
///
/// En plus du log et de la notification locale, envoie un message à
/// [kNseraGeofenceIsolatePortName] pour [destinationArrivalProvider] (Riverpod).
@pragma('vm:entry-point')
Future<void> nseraGeofenceCallback(GeofenceCallbackParams params) async {
  developer.log(
    'nsera_geofence: ${params.event} | ${params.geofences.map((e) => e.id).join(', ')}',
    name: 'nsera.geofence',
  );

  if (params.event != GeofenceEvent.enter) {
    return;
  }

  await LocalNotificationsService.instance.ensureInitialized();

  for (final g in params.geofences) {
    final tripId = tripIdFromNseraGeofenceId(g.id);
    if (tripId == null) {
      continue;
    }

    final port =
        IsolateNameServer.lookupPortByName(kNseraGeofenceIsolatePortName);
    port?.send(<String, dynamic>{
      'tripId': tripId,
      'event': params.event.name,
      'at': DateTime.now().toUtc().toIso8601String(),
      if (params.location != null) 'lat': params.location!.latitude,
      if (params.location != null) 'lng': params.location!.longitude,
    });

    await LocalNotificationsService.instance.showDestinationArrival(
      tripId: tripId,
      title: 'Destination proche',
      body:
          'Vous êtes entré dans la zone autour de votre favori (trajet $tripId). '
          'API de notification contacts : à brancher.',
    );
  }
}
