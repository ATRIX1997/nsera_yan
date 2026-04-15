import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../sync/api_json.dart';
import 'isar_provider.dart';
import 'nsera_collections.dart';
import '../../features/trips/presentation/trips_providers.dart';

/// Mise à jour locale de l’ETA affichée (sans appel API — persistance Isar).
class TripLocalRepository {
  TripLocalRepository(this.ref);

  final Ref ref;

  Future<void> setDisplayedEta({
    required String serverTripId,
    required double etaMinutes,
  }) async {
    final isar = await ref.read(isarProvider.future);
    await isar.writeTxn(() async {
      final row = isar.tripLocals.getByServerIdSync(serverTripId);
      if (row == null) {
        return;
      }
      row.localDisplayedEtaMinutes = etaMinutes;
      row.localDisplayedEtaAt = DateTime.now().toUtc();
      await isar.tripLocals.put(row);
    });
    ref.invalidate(tripsListProvider);
    ref.invalidate(activeTripProvider);
    ref.invalidate(tripByIdProvider(serverTripId));
  }

  int _marginMinutesFromApi(Map<String, dynamic> m) {
    final v = m['safetyMarginMinutes'] ?? m['marginMinutes'];
    if (v is num) {
      return v.toInt();
    }
    return 0;
  }

  /// Fusionne une réponse API trajet dans Isar en conservant l’ETA locale affichée.
  Future<void> upsertTripFromApi(Map<String, dynamic> m) async {
    final isar = await ref.read(isarProvider.future);
    final now = DateTime.now().toUtc();
    final serverId = m['id']! as String;
    await isar.writeTxn(() async {
      final existing = isar.tripLocals.getByServerIdSync(serverId);
      final destinationId = m['destinationId']! as String;
      final fav = isar.favoriteDestinationLocals.getByServerIdSync(destinationId);
      final label = fav?.name ?? destinationId;
      final row = existing ?? TripLocal();
      row.serverId = serverId;
      row.destinationId = destinationId;
      row.destinationLabelCached = label;
      row.marginMinutes = _marginMinutesFromApi(m);
      row.status =
          (m['status'] as String?) ?? existing?.status ?? 'active';
      row.createdAtRemote =
          parseRemoteDateTime(m['startedAt'] ?? m['createdAt']);
      row.updatedAtRemote =
          parseRemoteDateTime(m['updatedAt'] ?? m['startedAt']);
      row.lastSyncedAt = now;
      final exp = m['expectedArrivalAt'];
      row.expectedArrivalAtRemote =
          exp == null ? null : parseRemoteDateTime(exp);
      if (existing != null) {
        row.localDisplayedEtaMinutes = existing.localDisplayedEtaMinutes;
        row.localDisplayedEtaAt = existing.localDisplayedEtaAt;
        row.lastGeofenceEnterAtUtc = existing.lastGeofenceEnterAtUtc;
        row.lastGeofenceEnterLat = existing.lastGeofenceEnterLat;
        row.lastGeofenceEnterLng = existing.lastGeofenceEnterLng;
      }
      await isar.tripLocals.put(row);
    });
    ref.invalidate(tripsListProvider);
    ref.invalidate(activeTripProvider);
    ref.invalidate(tripByIdProvider(serverId));
  }

  Future<void> recordGeofenceEnter({
    required String serverTripId,
    required DateTime atUtc,
    double? lat,
    double? lng,
  }) async {
    final isar = await ref.read(isarProvider.future);
    await isar.writeTxn(() async {
      final row = isar.tripLocals.getByServerIdSync(serverTripId);
      if (row == null) {
        return;
      }
      row.lastGeofenceEnterAtUtc = atUtc;
      row.lastGeofenceEnterLat = lat;
      row.lastGeofenceEnterLng = lng;
      await isar.tripLocals.put(row);
    });
    ref.invalidate(tripByIdProvider(serverTripId));
    ref.invalidate(tripsListProvider);
    ref.invalidate(activeTripProvider);
  }

  /// Mise à jour optimiste du statut (ex. avant PATCH réseau).
  Future<void> setTripStatusLocal(String serverTripId, String status) async {
    final isar = await ref.read(isarProvider.future);
    await isar.writeTxn(() async {
      final row = isar.tripLocals.getByServerIdSync(serverTripId);
      if (row == null) {
        return;
      }
      row.status = status;
      row.updatedAtRemote = DateTime.now().toUtc();
      await isar.tripLocals.put(row);
    });
    ref.invalidate(tripsListProvider);
    ref.invalidate(activeTripProvider);
    ref.invalidate(tripByIdProvider(serverTripId));
  }
}

final tripLocalRepositoryProvider = Provider<TripLocalRepository>((ref) {
  return TripLocalRepository(ref);
});
