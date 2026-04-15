import '../config/geofence_config.dart';

/// Identifiant de géofence côté OS : préfixe + UUID trajet serveur.
String nseraGeofenceIdForTrip(String tripServerId) => 'nsera_trip_$tripServerId';

/// Extrait l’id trajet serveur depuis [nseraGeofenceIdForTrip], ou `null`.
String? tripIdFromNseraGeofenceId(String geofenceId) {
  const p = 'nsera_trip_';
  if (!geofenceId.startsWith(p)) {
    return null;
  }
  return geofenceId.substring(p.length);
}

/// Nom du port [IsolateNameServer] pour relayer les événements vers l’isolate UI.
const String kNseraGeofenceIsolatePortName = 'nsera_geofence_events';

// --- Rayon MVP (configurable) -------------------------------------------------

/// Rayon de la zone destination en mètres (cercle autour du point favori).
///
/// **MVP** : `GeofenceConfig.destinationRadiusMeters` via `--dart-define`.
/// **V2** : adapter selon précision GPS, type de lieu, vitesse d’approche, etc.
///
/// **Repères plateforme** :
/// - Android Geofencing API : rayon minimum effectif souvent ~100–150 m ;
/// - iOS `CLCircularRegion` : le système peut fusionner ou quantifier les régions.
double get kDestinationGeofenceRadiusMeters => GeofenceConfig.destinationRadiusMeters;

/// Délai de « réactivité » Android (économie batterie vs latence). L’OS peut
/// encore agréger ou retarder les transitions. iOS : non applicable de la même façon.
const Duration kAndroidGeofenceNotificationResponsiveness = Duration(minutes: 2);

/// Expiration côté Android (évite des géofences orphelines indéfiniment).
const Duration kGeofenceAndroidExpiration = Duration(days: 3);
