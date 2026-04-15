import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../domain/favorite_destination.dart';

final favoriteDestinationsNotifierProvider =
    AsyncNotifierProvider<FavoriteDestinationsNotifier, List<FavoriteDestination>>(
  FavoriteDestinationsNotifier.new,
);

class FavoriteDestinationsNotifier extends AsyncNotifier<List<FavoriteDestination>> {
  @override
  Future<List<FavoriteDestination>> build() async {
    final api = ref.read(nseraApiClientProvider);
    final raw = await api.getFavoriteDestinations();
    return raw
        .map((e) => FavoriteDestination.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> reload() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final api = ref.read(nseraApiClientProvider);
      final raw = await api.getFavoriteDestinations();
      return raw
          .map((e) => FavoriteDestination.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    });
  }
}
