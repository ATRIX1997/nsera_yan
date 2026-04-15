/// Rayon de la géofence destination (mètres), **sans valeur secrète** : uniquement `dart-define`.
///
/// Surcharge build :
/// `flutter run --dart-define=NSERA_DESTINATION_GEOFENCE_RADIUS_METERS=200`
///
/// Repères : Android/iOS peuvent arrondir ou différer ; éviter moins de 100 m en prod sans tests terrain.
abstract final class GeofenceConfig {
  static const String _radiusEnv = String.fromEnvironment(
    'NSERA_DESTINATION_GEOFENCE_RADIUS_METERS',
    defaultValue: '150',
  );

  static double get destinationRadiusMeters =>
      double.tryParse(_radiusEnv) ?? 150;
}
