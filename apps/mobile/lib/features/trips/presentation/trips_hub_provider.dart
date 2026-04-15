import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/storage/isar_provider.dart';
import '../../../core/storage/nsera_collections.dart';
import '../data/trip_api_mapper.dart';
import '../domain/trip.dart';

/// Taille de page pour l’historique sur l’accueil.
const int kTripsHubPageSize = 20;

/// État du hub trajets (actif API + historique paginé).
class TripsHubState {
  const TripsHubState({
    required this.activeTrip,
    required this.historyTrips,
    required this.total,
    required this.nextApiOffset,
    this.isLoadingMore = false,
  });

  final Trip? activeTrip;
  final List<Trip> historyTrips;
  /// Total d’éléments côté serveur (tous statuts confondus dans la liste paginée).
  final int total;
  /// Prochain `offset` à envoyer à GET /trips.
  final int nextApiOffset;
  final bool isLoadingMore;

  bool get hasMore => nextApiOffset < total;

  TripsHubState copyWith({
    Trip? activeTrip,
    List<Trip>? historyTrips,
    int? total,
    int? nextApiOffset,
    bool? isLoadingMore,
  }) {
    return TripsHubState(
      activeTrip: activeTrip ?? this.activeTrip,
      historyTrips: historyTrips ?? this.historyTrips,
      total: total ?? this.total,
      nextApiOffset: nextApiOffset ?? this.nextApiOffset,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

final tripsHubNotifierProvider =
    AsyncNotifierProvider<TripsHubNotifier, TripsHubState>(TripsHubNotifier.new);

class TripsHubNotifier extends AsyncNotifier<TripsHubState> {
  @override
  Future<TripsHubState> build() async {
    return _loadInitial();
  }

  Future<TripsHubState> _loadInitial() async {
    final api = ref.read(nseraApiClientProvider);
    final isar = await ref.read(isarProvider.future);

    final activeMap = await api.getActiveTrip();
    Trip? active;
    if (activeMap != null) {
      final destId = activeMap['destinationId'] as String;
      final fav = await isar.favoriteDestinationLocals.getByServerId(destId);
      active = tripFromApiRow(activeMap, fav?.name ?? destId);
    }

    final page = await api.getTripsPaged(limit: kTripsHubPageSize, offset: 0);
    final activeId = active?.id;
    final history = await _mapHistoryRows(page.items, isar, skipId: activeId);

    final nextOff = page.offset + page.items.length;
    return TripsHubState(
      activeTrip: active,
      historyTrips: history,
      total: page.total,
      nextApiOffset: nextOff,
    );
  }

  Future<List<Trip>> _mapHistoryRows(
    List<Map<String, dynamic>> rows,
    Isar isar, {
    String? skipId,
  }) async {
    final out = <Trip>[];
    for (final m in rows) {
      final id = m['id'] as String;
      if (skipId != null && id == skipId) {
        continue;
      }
      final destId = m['destinationId'] as String;
      final fav = await isar.favoriteDestinationLocals.getByServerId(destId);
      out.add(tripFromApiRow(m, fav?.name ?? destId));
    }
    return out;
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_loadInitial);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) {
      return;
    }

    state = AsyncData(current.copyWith(isLoadingMore: true));

    try {
      final api = ref.read(nseraApiClientProvider);
      final isar = await ref.read(isarProvider.future);
      final page = await api.getTripsPaged(
        limit: kTripsHubPageSize,
        offset: current.nextApiOffset,
      );
      final activeId = current.activeTrip?.id;
      final batch = await _mapHistoryRows(page.items, isar, skipId: activeId);

      final merged = [...current.historyTrips, ...batch];
      final nextOff = page.offset + page.items.length;

      state = AsyncData(
        current.copyWith(
          historyTrips: merged,
          total: page.total,
          nextApiOffset: nextOff,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      state = AsyncData(current.copyWith(isLoadingMore: false));
    }
  }
}
