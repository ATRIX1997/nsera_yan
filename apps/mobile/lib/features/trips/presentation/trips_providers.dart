import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../core/storage/isar_provider.dart';
import '../../../core/storage/nsera_collections.dart';
import '../../../core/storage/pending_trip_actions_repository.dart';
import '../domain/trip.dart';

Trip tripFromLocal(TripLocal row) {
  return Trip(
    id: row.serverId,
    destinationLabel: row.destinationLabelCached,
    statusKey: row.status,
    displayedEtaMinutes: row.localDisplayedEtaMinutes,
    displayedEtaAt: row.localDisplayedEtaAt,
    marginMinutes: row.marginMinutes,
    createdAtRemote: row.createdAtRemote,
    expectedArrivalAt: row.expectedArrivalAtRemote,
    lastGeofenceEnterAtUtc: row.lastGeofenceEnterAtUtc,
    lastGeofenceEnterLat: row.lastGeofenceEnterLat,
    lastGeofenceEnterLng: row.lastGeofenceEnterLng,
  );
}

/// Trajets lus depuis Isar (tri par `createdAtRemote` décroissant).
final tripsListProvider = FutureProvider<List<Trip>>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  final rows = await isar.tripLocals
      .where()
      .anyId()
      .sortByCreatedAtRemoteDesc()
      .findAll();
  return rows.map(tripFromLocal).toList();
});

/// Premier trajet encore en cours (ACTIVE / alertes) — pour bannières ou raccourcis.
final activeTripProvider = FutureProvider<Trip?>((ref) async {
  final trips = await ref.watch(tripsListProvider.future);
  for (final t in trips) {
    if (t.isOngoing) {
      return t;
    }
  }
  return null;
});

/// Détail d’un trajet par id serveur (UUID).
final tripByIdProvider =
    FutureProvider.family<Trip?, String>((ref, serverTripId) async {
  final isar = await ref.watch(isarProvider.future);
  final row = isar.tripLocals.getByServerIdSync(serverTripId);
  if (row == null) {
    return null;
  }
  return tripFromLocal(row);
});

/// Coordonnées du favori lié au trajet (pour géofence destination).
final tripDestinationLocationProvider = FutureProvider.family<
    ({double lat, double lng})?, String>((ref, tripServerId) async {
  final isar = await ref.watch(isarProvider.future);
  final row = isar.tripLocals.getByServerIdSync(tripServerId);
  if (row == null) {
    return null;
  }
  final fav =
      isar.favoriteDestinationLocals.getByServerIdSync(row.destinationId);
  if (fav == null) {
    return null;
  }
  return (lat: fav.lat, lng: fav.lng);
});

/// `true` si une complétion trajet est en file offline (Isar).
final tripPendingCompleteProvider =
    FutureProvider.family<bool, String>((ref, tripServerId) async {
  final rows = await ref
      .read(pendingTripActionsRepositoryProvider)
      .listTripCompletePending();
  return rows.any((r) => r.tripServerId == tripServerId);
});
