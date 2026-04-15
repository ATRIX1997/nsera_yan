import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Événement « entrée zone destination » (relai isolate → UI → futur appel API).
class DestinationArrivalEvent {
  const DestinationArrivalEvent({
    required this.tripId,
    required this.eventName,
    required this.receivedAtUtc,
    this.latitude,
    this.longitude,
  });

  final String tripId;
  final String eventName;
  final DateTime receivedAtUtc;
  final double? latitude;
  final double? longitude;
}

class DestinationArrivalNotifier extends StateNotifier<DestinationArrivalEvent?> {
  DestinationArrivalNotifier() : super(null);

  void reportFromIsolate(Map<String, dynamic> raw) {
    final tripId = raw['tripId'] as String?;
    if (tripId == null) {
      return;
    }
    state = DestinationArrivalEvent(
      tripId: tripId,
      eventName: raw['event'] as String? ?? 'unknown',
      receivedAtUtc: DateTime.tryParse(raw['at'] as String? ?? '')?.toUtc() ??
          DateTime.now().toUtc(),
      latitude: (raw['lat'] as num?)?.toDouble(),
      longitude: (raw['lng'] as num?)?.toDouble(),
    );
  }

  void clear() => state = null;
}

final destinationArrivalProvider =
    StateNotifierProvider<DestinationArrivalNotifier, DestinationArrivalEvent?>(
  (ref) => DestinationArrivalNotifier(),
);
