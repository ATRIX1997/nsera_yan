import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/nsera_api_errors.dart';
import '../../../core/api/auth_token_provider.dart';
import '../../../core/geofence/destination_geofence_service.dart';
import '../../../core/network/connectivity_provider.dart';
import '../../../core/storage/isar_provider.dart';
import '../../../core/storage/nsera_collections.dart';
import '../../../core/storage/pending_trip_actions_repository.dart';
import '../../../core/storage/trip_local_repository.dart';
import '../domain/trip.dart';
import '../presentation/trips_hub_provider.dart';
import '../presentation/trips_providers.dart';

/// Résultat d’une tentative de clôture trajet (réseau / file offline).
enum CompleteTripResult {
  success,
  queuedOffline,
  failed,
}

/// Actions métier trajets (API + Isar + file offline). FCM : point d’accroche déjà dans `FcmLifecycle`.
class TripsActions {
  TripsActions(this.ref);

  final Ref ref;

  bool _dioLooksOffline(DioException e) {
    return e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError ||
        e.response == null;
  }

  Future<Trip> createTrip({
    required String destinationId,
    required int marginMinutes,
  }) async {
    final repo = ref.read(tripLocalRepositoryProvider);
    final api = ref.read(nseraApiClientProvider);
    final raw = await api.createTrip(
      destinationId: destinationId,
      safetyMarginMinutes: marginMinutes,
    );
    await repo.upsertTripFromApi(Map<String, dynamic>.from(raw));
    final isar = await ref.read(isarProvider.future);
    final id = raw['id']! as String;
    final row = isar.tripLocals.getByServerIdSync(id);
    if (row == null) {
      throw StateError('Trajet créé introuvable en local après upsert');
    }
    ref.invalidate(tripsHubNotifierProvider);
    ref.invalidate(tripsListProvider);
    ref.invalidate(activeTripProvider);
    return tripFromLocal(row);
  }

  /// `POST /trips/:id/complete` — ou file Isar si hors ligne / erreur réseau.
  Future<({CompleteTripResult result, String? errorHint})> completeTrip(String tripId) async {
    final repo = ref.read(tripLocalRepositoryProvider);
    final api = ref.read(nseraApiClientProvider);
    final pending = ref.read(pendingTripActionsRepositoryProvider);
    final online = await isDeviceOnline();
    if (!online) {
      await pending.enqueueTripComplete(tripId);
      ref.invalidate(tripPendingCompleteProvider(tripId));
      return (result: CompleteTripResult.queuedOffline, errorHint: null);
    }
    try {
      final raw = await api.completeTrip(tripId);
      await repo.upsertTripFromApi(Map<String, dynamic>.from(raw));
      await _removePendingCompleteIfAny(tripId);
      await ref.read(destinationGeofenceServiceProvider).unregisterTrip(tripId);
      ref.invalidate(tripPendingCompleteProvider(tripId));
      ref.invalidate(tripsHubNotifierProvider);
      ref.invalidate(tripsListProvider);
      ref.invalidate(activeTripProvider);
      return (result: CompleteTripResult.success, errorHint: null);
    } on DioException catch (e) {
      if (_dioLooksOffline(e)) {
        await pending.enqueueTripComplete(tripId);
        ref.invalidate(tripPendingCompleteProvider(tripId));
        return (result: CompleteTripResult.queuedOffline, errorHint: null);
      }
      return (result: CompleteTripResult.failed, errorHint: nseraUserFacingApiError(e));
    } catch (e) {
      return (result: CompleteTripResult.failed, errorHint: nseraUserFacingApiError(e));
    }
  }

  Future<void> _removePendingCompleteIfAny(String tripId) async {
    final pending = ref.read(pendingTripActionsRepositoryProvider);
    final rows = await pending.listTripCompletePending();
    for (final r in rows) {
      if (r.tripServerId == tripId) {
        await pending.deleteById(r.id);
      }
    }
  }

  /// Après entrée géofence : journal local puis même logique que [completeTrip].
  Future<({CompleteTripResult result, String? errorHint})> completeTripAfterGeofenceEntry({
    required String tripId,
    required DateTime enteredAtUtc,
    double? lat,
    double? lng,
  }) async {
    await ref.read(tripLocalRepositoryProvider).recordGeofenceEnter(
          serverTripId: tripId,
          atUtc: enteredAtUtc,
          lat: lat,
          lng: lng,
        );
    return completeTrip(tripId);
  }

  /// À appeler au démarrage / retour app / sync : rejoue les complétions en attente.
  Future<void> flushPendingTripCompleteActions() async {
    if (!await isDeviceOnline()) {
      return;
    }
    final token = ref.read(authTokenProvider);
    if (token == null || token.isEmpty) {
      return;
    }
    final pending = ref.read(pendingTripActionsRepositoryProvider);
    final api = ref.read(nseraApiClientProvider);
    final repo = ref.read(tripLocalRepositoryProvider);
    final rows = await pending.listTripCompletePending();
    final touchedTripIds = rows.map((p) => p.tripServerId).toSet();
    for (final p in rows) {
      try {
        final raw = await api.completeTrip(p.tripServerId);
        await repo.upsertTripFromApi(Map<String, dynamic>.from(raw));
        await pending.deleteById(p.id);
        await ref.read(destinationGeofenceServiceProvider).unregisterTrip(p.tripServerId);
      } on DioException catch (e) {
        if (_dioLooksOffline(e)) {
          await pending.recordFailure(p.id, e.message ?? 'offline');
          return;
        }
        await pending.recordFailure(p.id, e.message ?? 'http');
      } catch (e) {
        await pending.recordFailure(p.id, e.toString());
      }
    }
    ref.invalidate(tripsListProvider);
    ref.invalidate(activeTripProvider);
    ref.invalidate(tripsHubNotifierProvider);
    for (final id in touchedTripIds) {
      ref.invalidate(tripPendingCompleteProvider(id));
    }
  }

  /// `POST /trips/:id/ack-arrival` — check-in sécurité (alerte / prolongation ETA).
  Future<void> ackArrival(
    String tripId, {
    required String outcome,
    int? extendEtaMinutes,
  }) async {
    final api = ref.read(nseraApiClientProvider);
    final repo = ref.read(tripLocalRepositoryProvider);
    final raw = await api.postAckArrival(
      tripId,
      outcome: outcome,
      extendEtaMinutes: extendEtaMinutes,
    );
    await repo.upsertTripFromApi(Map<String, dynamic>.from(raw));
    final status = (raw['status'] as String?)?.toUpperCase();
    if (status == 'COMPLETED' || status == 'CANCELLED') {
      await ref.read(destinationGeofenceServiceProvider).unregisterTrip(tripId);
    }
    ref.invalidate(tripByIdProvider(tripId));
    ref.invalidate(tripsListProvider);
    ref.invalidate(activeTripProvider);
    ref.invalidate(tripsHubNotifierProvider);
  }

  /// `POST /trips/:id/confirm-safe` — trajet `active` uniquement côté API.
  Future<void> confirmSafe(String tripId) async {
    final api = ref.read(nseraApiClientProvider);
    final repo = ref.read(tripLocalRepositoryProvider);
    final raw = await api.postConfirmSafe(tripId);
    await repo.upsertTripFromApi(Map<String, dynamic>.from(raw));
    ref.invalidate(tripByIdProvider(tripId));
    ref.invalidate(tripsListProvider);
    ref.invalidate(activeTripProvider);
    ref.invalidate(tripsHubNotifierProvider);
  }

  /// `PATCH /trips/:id` + `cancel`.
  Future<void> cancelTrip(String tripId) async {
    final api = ref.read(nseraApiClientProvider);
    final repo = ref.read(tripLocalRepositoryProvider);
    final raw = await api.patchTripAction(tripId: tripId, action: 'cancel');
    await repo.upsertTripFromApi(Map<String, dynamic>.from(raw));
    await ref.read(destinationGeofenceServiceProvider).unregisterTrip(tripId);
    ref.invalidate(tripByIdProvider(tripId));
    ref.invalidate(tripsListProvider);
    ref.invalidate(activeTripProvider);
    ref.invalidate(tripsHubNotifierProvider);
  }

  /// Optimiste ALERT_PENDING puis `PATCH /trips/:id` + `enter_alert_pending`.
  Future<void> simulateDelay(String tripId) async {
    final repo = ref.read(tripLocalRepositoryProvider);
    final api = ref.read(nseraApiClientProvider);
    await repo.setTripStatusLocal(tripId, 'alert_pending');
    try {
      final raw = await api.patchTripAction(
        tripId: tripId,
        action: 'enter_alert_pending',
      );
      await repo.upsertTripFromApi(Map<String, dynamic>.from(raw));
    } on DioException {
      rethrow;
    }
  }
}

final tripsActionsProvider = Provider<TripsActions>((ref) => TripsActions(ref));
