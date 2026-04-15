import 'package:flutter_riverpod/flutter_riverpod.dart';

/// UUID serveur attendu pour un `tripId` FCM / payload notification.
bool isLikelyTripServerId(String id) {
  if (id.isEmpty || id == 'trip_check_in') {
    return false;
  }
  return RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  ).hasMatch(id);
}

/// Une offre d’affichage UI (bottom sheet) suite à FCM `trip_check_in` ou tap notification.
class TripCheckInOffer {
  const TripCheckInOffer({
    required this.tripId,
    required this.navigateToTrip,
    required this.nonce,
  });

  final String tripId;
  final bool navigateToTrip;
  final int nonce;
}

class TripCheckInPromptNotifier extends StateNotifier<TripCheckInOffer?> {
  TripCheckInPromptNotifier() : super(null);

  int _n = 0;

  void offer(String tripId, {bool navigateToTrip = false}) {
    if (!isLikelyTripServerId(tripId)) {
      return;
    }
    state = TripCheckInOffer(
      tripId: tripId,
      navigateToTrip: navigateToTrip,
      nonce: ++_n,
    );
  }

  void clear() => state = null;
}

final tripCheckInPromptNotifierProvider =
    StateNotifierProvider<TripCheckInPromptNotifier, TripCheckInOffer?>(
  (ref) => TripCheckInPromptNotifier(),
);
