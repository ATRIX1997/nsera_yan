import '../../../core/sync/api_json.dart';
import '../domain/trip.dart';

/// Construit un [Trip] à partir d’une ligne API (GET /trips, /trips/active).
Trip tripFromApiRow(Map<String, dynamic> m, String destinationLabel) {
  final status = m['status'];
  return Trip(
    id: m['id'] as String,
    destinationLabel: destinationLabel,
    statusKey: status is String ? status : 'UNKNOWN',
    marginMinutes: (m['safetyMarginMinutes'] as num?)?.toInt() ?? 0,
    createdAtRemote:
        m['startedAt'] != null ? parseRemoteDateTime(m['startedAt']) : null,
    expectedArrivalAt: m['expectedArrivalAt'] != null
        ? parseRemoteDateTime(m['expectedArrivalAt'])
        : null,
  );
}
