import 'package:geolocator/geolocator.dart';

/// Position **premier plan** via [geolocator] (affichage / debug).
///
/// La **détection d’arrivée en arrière-plan** repose sur [native_geofence] (OS),
/// pas sur un flux GPS continu (meilleure batterie). Voir `lib/core/geofence/GEOFENCE.md` et README.
class NseraLocationService {
  const NseraLocationService._();

  static Future<bool> locationServicesEnabled() =>
      Geolocator.isLocationServiceEnabled();

  static Future<LocationPermission> checkPermission() =>
      Geolocator.checkPermission();

  static Future<LocationPermission> requestPermission() =>
      Geolocator.requestPermission();

  /// Une lecture ponctuelle si les droits et le service sont OK ; sinon `null`.
  static Future<Position?> getCurrentPositionOrNull() async {
    var permission = await checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }
    if (!await locationServicesEnabled()) {
      return null;
    }
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 20),
        ),
      );
    } catch (_) {
      return null;
    }
  }
}
