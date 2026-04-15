/// Modèle UI trajet (sourcé depuis Isar après sync ou champs locaux).
class Trip {
  const Trip({
    required this.id,
    required this.destinationLabel,
    required this.statusKey,
    this.displayedEtaMinutes,
    this.displayedEtaAt,
    this.marginMinutes = 0,
    this.createdAtRemote,
    this.expectedArrivalAt,
    this.lastGeofenceEnterAtUtc,
    this.lastGeofenceEnterLat,
    this.lastGeofenceEnterLng,
  });

  final String id;
  final String destinationLabel;

  /// Ex. ACTIVE, COMPLETED (API `TripStatus`).
  final String statusKey;

  /// ETA affichée (raffinement local / IA), persistée dans Isar.
  final double? displayedEtaMinutes;
  final DateTime? displayedEtaAt;

  /// Marge Safety Timer (minutes), telle que renvoyée par l’API.
  final int marginMinutes;

  /// Horodatage création côté serveur (UTC stocké, affichage en local au besoin).
  final DateTime? createdAtRemote;

  /// `expected_arrival_at` API (UTC).
  final DateTime? expectedArrivalAt;

  final DateTime? lastGeofenceEnterAtUtc;
  final double? lastGeofenceEnterLat;
  final double? lastGeofenceEnterLng;

  String get statusLabel {
    switch (statusKey.toUpperCase()) {
      case 'ACTIVE':
        return 'En cours';
      case 'COMPLETED':
        return 'Terminé';
      case 'ALERT_PENDING':
        return 'Alerte en attente';
      case 'ALERT_SENT':
        return 'Alerte envoyée';
      default:
        return statusKey;
    }
  }

  bool get isActive => statusKey.toUpperCase() == 'ACTIVE';

  /// Trajet encore « vivant » côté produit (avant clôture).
  bool get isOngoing {
    final s = statusKey.toUpperCase();
    return s == 'ACTIVE' ||
        s == 'ALERT_PENDING' ||
        s == 'ALERT_SENT';
  }

  /// Seul l’état ACTIVE permet la simulation de retard (transition vers ALERT_PENDING).
  bool get canSimulateDelay => isActive;

  /// Fin de fenêtre ETA + marge (UTC), alignée `tripEtaWithMarginEndsAt` côté API.
  DateTime? get safetyDeadlineUtc {
    final base = expectedArrivalAt;
    if (base != null) {
      return base.toUtc().add(Duration(minutes: marginMinutes));
    }
    final c = createdAtRemote;
    if (c != null) {
      return c.toUtc().add(Duration(minutes: marginMinutes));
    }
    return null;
  }

  /// `true` si l’instant courant dépasse ETA + marge (équivalent `isPastEtaDeadline` serveur).
  bool isPastSafetyDeadline([DateTime? at]) {
    final end = safetyDeadlineUtc;
    if (end == null) {
      return false;
    }
    final now = (at ?? DateTime.now()).toUtc();
    return now.isAfter(end);
  }
}
