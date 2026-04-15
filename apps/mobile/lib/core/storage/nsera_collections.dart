import 'package:isar/isar.dart';

part 'nsera_collections.g.dart';

/// Miroir local des destinations favorites (API Nest).
@collection
class FavoriteDestinationLocal {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String serverId;

  late String name;
  late double lat;
  late double lng;

  late DateTime createdAtRemote;
  late DateTime updatedAtRemote;

  DateTime? lastSyncedAt;
}

/// Miroir local des contacts de confiance.
@collection
class TrustedContactLocal {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String serverId;

  late String name;
  late String channel;

  late DateTime createdAtRemote;
  late DateTime updatedAtRemote;

  DateTime? lastSyncedAt;
}

/// Trajets synchronisés + champs locaux pour l’ETA affichée (trajet actif).
@collection
class TripLocal {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String serverId;

  late String destinationId;

  /// Libellé résolu au moment de la sync (depuis les favoris si possible).
  late String destinationLabelCached;

  late int marginMinutes;
  late String status;

  late DateTime createdAtRemote;
  late DateTime updatedAtRemote;

  double? localDisplayedEtaMinutes;
  DateTime? localDisplayedEtaAt;

  /// ETA cible renvoyée par l’API (`expectedArrivalAt`).
  DateTime? expectedArrivalAtRemote;

  /// Dernier passage « entrée zone » (géofence), pour l’écran trajet actif.
  DateTime? lastGeofenceEnterAtUtc;
  double? lastGeofenceEnterLat;
  double? lastGeofenceEnterLng;

  DateTime? lastSyncedAt;
}

/// Préférences app (une ligne, clé unique).
@collection
class AppSettingsLocal {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String key;

  /// Onboarding permissions (localisation + notifications) vu ou ignoré une fois.
  bool permissionsOnboardingDone = false;
}

/// File offline : actions API à rejouer (ex. `POST /trips/:id/complete`).
@collection
class PendingApiActionLocal {
  Id id = Isar.autoIncrement;

  @Index()
  late String tripServerId;

  /// Ex. `trip_complete`.
  late String actionKind;

  late DateTime createdAtUtc;
  int attemptCount = 0;
  String? lastError;
}
