import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:native_geofence/native_geofence.dart';

import '../storage/isar_provider.dart';
import '../storage/nsera_collections.dart';
import 'geofence_constants.dart';
import 'nsera_geofence_callback.dart';

/// Enregistre / retire les géofences natives pour les trajets en cours.
class DestinationGeofenceService {
  DestinationGeofenceService(this.ref);

  final Ref ref;

  static bool _ongoingStatus(String status) {
    final s = status.toUpperCase();
    return s == 'ACTIVE' || s == 'ALERT_PENDING' || s == 'ALERT_SENT';
  }

  Future<void> registerOngoingTrip({
    required String tripId,
    required double lat,
    required double lng,
  }) async {
    if (kIsWeb) {
      return;
    }
    final id = nseraGeofenceIdForTrip(tripId);
    final geofence = Geofence(
      id: id,
      location: Location(latitude: lat, longitude: lng),
      radiusMeters: kDestinationGeofenceRadiusMeters,
      triggers: {GeofenceEvent.enter},
      iosSettings: const IosGeofenceSettings(
        initialTrigger: false,
      ),
      androidSettings: AndroidGeofenceSettings(
        initialTriggers: const {},
        expiration: kGeofenceAndroidExpiration,
        notificationResponsiveness: kAndroidGeofenceNotificationResponsiveness,
      ),
    );
    await NativeGeofenceManager.instance.createGeofence(
      geofence,
      nseraGeofenceCallback,
    );
  }

  Future<void> unregisterTrip(String tripServerId) async {
    if (kIsWeb) {
      return;
    }
    try {
      await NativeGeofenceManager.instance
          .removeGeofenceById(nseraGeofenceIdForTrip(tripServerId));
    } catch (e) {
      debugPrint('unregisterTrip geofence: $e');
    }
  }

  /// Au cold start : ré-enregistrer les géofences pour trajets encore ouverts.
  Future<void> restoreOngoingTripsGeofences() async {
    if (kIsWeb) {
      return;
    }
    try {
      final isar = await ref.read(isarProvider.future);
      final rows = await isar.tripLocals
          .where()
          .anyId()
          .sortByCreatedAtRemoteDesc()
          .findAll();
      for (final row in rows) {
        if (!_ongoingStatus(row.status)) {
          continue;
        }
        final fav =
            isar.favoriteDestinationLocals.getByServerIdSync(row.destinationId);
        if (fav == null) {
          continue;
        }
        try {
          await registerOngoingTrip(
            tripId: row.serverId,
            lat: fav.lat,
            lng: fav.lng,
          );
        } catch (e) {
          debugPrint('restore geofence ${row.serverId}: $e');
        }
      }
    } catch (e) {
      debugPrint('restoreOngoingTripsGeofences: $e');
    }
  }
}

final destinationGeofenceServiceProvider =
    Provider<DestinationGeofenceService>((ref) {
  return DestinationGeofenceService(ref);
});
