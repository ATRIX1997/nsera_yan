import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../features/trips/application/trips_actions.dart' show tripsActionsProvider;
import '../api/api_providers.dart';
import '../api/auth_token_provider.dart';
import '../storage/isar_provider.dart';
import '../storage/nsera_collections.dart';
import 'api_json.dart';
import '../../features/trips/presentation/trips_hub_provider.dart';
import '../../features/trips/presentation/trips_providers.dart';

/// Sync « best effort » au démarrage : en ligne + JWT → remplace les collections locales par l’API.
class SyncService {
  SyncService(this.ref);

  final Ref ref;

  Future<bool> _isOnline() async {
    final r = await Connectivity().checkConnectivity();
    if (r.isEmpty) {
      return false;
    }
    return r.any((e) => e != ConnectivityResult.none);
  }

  int _marginMinutes(Map<String, dynamic> m) {
    final v = m['safetyMarginMinutes'] ?? m['marginMinutes'];
    if (v is num) {
      return v.toInt();
    }
    return 0;
  }

  Future<void> runStartupSync() async {
    if (!await _isOnline()) {
      return;
    }
    final token = ref.read(authTokenProvider);
    if (token == null || token.isEmpty) {
      return;
    }
    try {
      final isar = await ref.read(isarProvider.future);
      final api = ref.read(nseraApiClientProvider);
      final now = DateTime.now().toUtc();

      final favs = await api.getFavoriteDestinations();
      await isar.writeTxn(() async {
        await isar.favoriteDestinationLocals.clear();
        for (final raw in favs) {
          final m = Map<String, dynamic>.from(raw as Map);
          final row = FavoriteDestinationLocal()
            ..serverId = m['id']! as String
            ..name = m['name']! as String
            ..lat = (m['lat'] as num).toDouble()
            ..lng = (m['lng'] as num).toDouble()
            ..createdAtRemote = parseRemoteDateTime(m['createdAt'])
            ..updatedAtRemote = parseRemoteDateTime(m['updatedAt'])
            ..lastSyncedAt = now;
          await isar.favoriteDestinationLocals.put(row);
        }
      });

      final contacts = await api.getTrustedContacts();
      await isar.writeTxn(() async {
        await isar.trustedContactLocals.clear();
        for (final raw in contacts) {
          final m = Map<String, dynamic>.from(raw as Map);
          final row = TrustedContactLocal()
            ..serverId = m['id']! as String
            ..name = m['name']! as String
            ..channel = m['channel']! as String
            ..createdAtRemote = parseRemoteDateTime(m['createdAt'])
            ..updatedAtRemote = parseRemoteDateTime(m['updatedAt'])
            ..lastSyncedAt = now;
          await isar.trustedContactLocals.put(row);
        }
      });

      final trips = await api.getTrips();
      final previousEta = <String, (double?, DateTime?)>{};
      final previousGeofence = <String, (DateTime?, double?, double?)>{};
      for (final t in await isar.tripLocals
          .where()
          .anyId()
          .sortByCreatedAtRemoteDesc()
          .findAll()) {
        previousEta[t.serverId] = (t.localDisplayedEtaMinutes, t.localDisplayedEtaAt);
        previousGeofence[t.serverId] = (
          t.lastGeofenceEnterAtUtc,
          t.lastGeofenceEnterLat,
          t.lastGeofenceEnterLng,
        );
      }

      await isar.writeTxn(() async {
        await isar.tripLocals.clear();
        for (final raw in trips) {
          final m = Map<String, dynamic>.from(raw as Map);
          final serverId = m['id']! as String;
          final destinationId = m['destinationId']! as String;
          final fav = isar.favoriteDestinationLocals.getByServerIdSync(destinationId);
          final label = fav?.name ?? destinationId;
          final row = TripLocal()
            ..serverId = serverId
            ..destinationId = destinationId
            ..destinationLabelCached = label
            ..marginMinutes = _marginMinutes(m)
            ..status = m['status']! as String
            ..createdAtRemote =
                parseRemoteDateTime(m['startedAt'] ?? m['createdAt'])
            ..updatedAtRemote =
                parseRemoteDateTime(m['updatedAt'] ?? m['startedAt'])
            ..lastSyncedAt = now;
          final exp = m['expectedArrivalAt'];
          row.expectedArrivalAtRemote =
              exp == null ? null : parseRemoteDateTime(exp);
          final prev = previousEta[serverId];
          if (prev != null) {
            row.localDisplayedEtaMinutes = prev.$1;
            row.localDisplayedEtaAt = prev.$2;
          }
          final pg = previousGeofence[serverId];
          if (pg != null) {
            row.lastGeofenceEnterAtUtc = pg.$1;
            row.lastGeofenceEnterLat = pg.$2;
            row.lastGeofenceEnterLng = pg.$3;
          }
          await isar.tripLocals.put(row);
        }
      });

      ref.invalidate(tripsListProvider);
      ref.invalidate(activeTripProvider);
      ref.invalidate(tripsHubNotifierProvider);

      await ref.read(tripsActionsProvider).flushPendingTripCompleteActions();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return;
      }
    } catch (_) {
      // réseau / parse : ignorer (lecture locale)
    }
  }
}

final syncServiceProvider = Provider<SyncService>((ref) => SyncService(ref));
