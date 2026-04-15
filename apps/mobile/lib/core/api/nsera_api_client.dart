import 'package:dio/dio.dart';

/// Client REST vers l’API Nest (endpoints JWT sauf `/health`).
///
/// Contrat aligné Nest : `safetyMarginMinutes`, `POST /trips/:id/complete`, `PATCH /trips/:id` + `{ action }`.
class NseraApiClient {
  NseraApiClient(this._dio);

  final Dio _dio;

  Dio get dio => _dio;

  Future<Map<String, dynamic>> getHealth() async {
    final response = await _dio.get<Map<String, dynamic>>('/health');
    return response.data ?? <String, dynamic>{};
  }

  Future<List<dynamic>> getFavoriteDestinations() async {
    final response = await _dio.get<dynamic>('/favorite-destinations');
    final data = response.data;
    if (data is List) {
      return data;
    }
    return [];
  }

  Future<List<dynamic>> getTrustedContacts() async {
    final response = await _dio.get<dynamic>('/trusted-contacts');
    final data = response.data;
    if (data is List) {
      return data;
    }
    return [];
  }

  Future<Map<String, dynamic>> createFavoriteDestination({
    required String name,
    required double lat,
    required double lng,
    String? addressText,
  }) async {
    final body = <String, dynamic>{
      'name': name,
      'lat': lat,
      'lng': lng,
    };
    if (addressText != null && addressText.isNotEmpty) {
      body['addressText'] = addressText;
    }
    final response = await _dio.post<Map<String, dynamic>>('/favorite-destinations', data: body);
    return Map<String, dynamic>.from(response.data ?? const {});
  }

  Future<Map<String, dynamic>> updateFavoriteDestination({
    required String id,
    String? name,
    double? lat,
    double? lng,
    String? addressText,
  }) async {
    final body = <String, dynamic>{};
    if (name != null) {
      body['name'] = name;
    }
    if (lat != null) {
      body['lat'] = lat;
    }
    if (lng != null) {
      body['lng'] = lng;
    }
    if (addressText != null && addressText.isNotEmpty) {
      body['addressText'] = addressText;
    }
    final response = await _dio.patch<Map<String, dynamic>>(
      '/favorite-destinations/$id',
      data: body,
    );
    return Map<String, dynamic>.from(response.data ?? const {});
  }

  Future<void> deleteFavoriteDestination(String id) async {
    await _dio.delete<void>('/favorite-destinations/$id');
  }

  Future<Map<String, dynamic>> getFavoriteDestination(String id) async {
    final response = await _dio.get<Map<String, dynamic>>('/favorite-destinations/$id');
    return Map<String, dynamic>.from(response.data ?? const {});
  }

  Future<Map<String, dynamic>> createTrustedContact({
    required String name,
    required String phoneE164,
    required String channel,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/trusted-contacts',
      data: <String, dynamic>{
        'name': name,
        'phoneE164': phoneE164,
        'channel': channel,
      },
    );
    return Map<String, dynamic>.from(response.data ?? const {});
  }

  Future<Map<String, dynamic>> updateTrustedContact({
    required String id,
    String? name,
    String? phoneE164,
    String? channel,
  }) async {
    final body = <String, dynamic>{};
    if (name != null) {
      body['name'] = name;
    }
    if (phoneE164 != null) {
      body['phoneE164'] = phoneE164;
    }
    if (channel != null) {
      body['channel'] = channel;
    }
    final response = await _dio.patch<Map<String, dynamic>>(
      '/trusted-contacts/$id',
      data: body,
    );
    return Map<String, dynamic>.from(response.data ?? const {});
  }

  Future<void> deleteTrustedContact(String id) async {
    await _dio.delete<void>('/trusted-contacts/$id');
  }

  Future<Map<String, dynamic>> getTrustedContact(String id) async {
    final response = await _dio.get<Map<String, dynamic>>('/trusted-contacts/$id');
    return Map<String, dynamic>.from(response.data ?? const {});
  }

  /// Historique paginé : `{ items, total, limit, offset }`.
  Future<List<dynamic>> getTrips({int limit = 100, int offset = 0}) async {
    final page = await getTripsPaged(limit: limit, offset: offset);
    return page.items;
  }

  /// Réponse complète pour pagination (hub trajets).
  Future<
      ({
        List<Map<String, dynamic>> items,
        int total,
        int limit,
        int offset,
      })> getTripsPaged({
    int limit = 20,
    int offset = 0,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/trips',
      queryParameters: <String, dynamic>{
        'limit': limit,
        'offset': offset,
      },
    );
    final data = response.data ?? <String, dynamic>{};
    final raw = data['items'];
    final items = <Map<String, dynamic>>[];
    if (raw is List) {
      for (final e in raw) {
        if (e is Map) {
          items.add(Map<String, dynamic>.from(e));
        }
      }
    }
    final total = (data['total'] as num?)?.toInt() ?? items.length;
    final lim = (data['limit'] as num?)?.toInt() ?? limit;
    final off = (data['offset'] as num?)?.toInt() ?? offset;
    return (items: items, total: total, limit: lim, offset: off);
  }

  Future<Map<String, dynamic>?> getActiveTrip() async {
    final response = await _dio.get<Map<String, dynamic>>('/trips/active');
    final trip = response.data?['trip'];
    if (trip is Map<String, dynamic>) {
      return Map<String, dynamic>.from(trip);
    }
    return null;
  }

  Future<Map<String, dynamic>> createTrip({
    required String destinationId,
    required int safetyMarginMinutes,
    int? estimatedTravelMinutes,
  }) async {
    final body = <String, dynamic>{
      'destinationId': destinationId,
      'safetyMarginMinutes': safetyMarginMinutes,
    };
    if (estimatedTravelMinutes != null) {
      body['estimatedTravelMinutes'] = estimatedTravelMinutes;
    }
    final response = await _dio.post<Map<String, dynamic>>('/trips', data: body);
    return Map<String, dynamic>.from(response.data ?? const {});
  }

  Future<Map<String, dynamic>> patchTripAction({
    required String tripId,
    required String action,
  }) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/trips/$tripId',
      data: <String, dynamic>{'action': action},
    );
    return Map<String, dynamic>.from(response.data ?? const {});
  }

  /// Clôture trajet (arrivée confirmée).
  Future<Map<String, dynamic>> completeTrip(String tripId) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/trips/$tripId/complete',
    );
    return Map<String, dynamic>.from(response.data ?? const {});
  }

  /// Accusé check-in sécurité : `outcome` = `continue` | `arrived` (voir README API).
  Future<Map<String, dynamic>> postAckArrival(
    String tripId, {
    required String outcome,
    int? extendEtaMinutes,
  }) async {
    final body = <String, dynamic>{'outcome': outcome};
    if (extendEtaMinutes != null) {
      body['extendEtaMinutes'] = extendEtaMinutes;
    }
    final response = await _dio.post<Map<String, dynamic>>(
      '/trips/$tripId/ack-arrival',
      data: body,
    );
    return Map<String, dynamic>.from(response.data ?? const {});
  }

  /// Confirmation proactive « tout va bien » (trajet `active`).
  Future<Map<String, dynamic>> postConfirmSafe(String tripId, {String? note}) async {
    final body = <String, dynamic>{};
    if (note != null && note.isNotEmpty) {
      body['note'] = note;
    }
    final response = await _dio.post<Map<String, dynamic>>(
      '/trips/$tripId/confirm-safe',
      data: body,
    );
    return Map<String, dynamic>.from(response.data ?? const {});
  }

  /// Heartbeat optionnel (safety timer serveur).
  Future<Map<String, dynamic>> postTripHeartbeat({
    required String tripId,
    double? lat,
    double? lng,
  }) async {
    final body = <String, dynamic>{};
    if (lat != null) {
      body['lat'] = lat;
    }
    if (lng != null) {
      body['lng'] = lng;
    }
    final response = await _dio.post<Map<String, dynamic>>(
      '/trips/$tripId/heartbeat',
      data: body,
    );
    return Map<String, dynamic>.from(response.data ?? const {});
  }

  /// Enregistre le token FCM pour l’utilisateur authentifié (JWT requis).
  Future<Map<String, dynamic>> postRegisterFcmToken({
    required String token,
    String? platform,
  }) async {
    final body = <String, dynamic>{'token': token};
    if (platform != null && platform.isNotEmpty) {
      body['platform'] = platform;
    }
    final response = await _dio.post<Map<String, dynamic>>(
      '/devices/fcm-token',
      data: body,
    );
    return Map<String, dynamic>.from(response.data ?? const {});
  }

  /// Retire un token FCM pour l’utilisateur courant (JWT requis).
  Future<void> deleteFcmToken({required String token}) async {
    await _dio.delete<void>(
      '/devices/fcm-token',
      data: <String, dynamic>{'token': token},
    );
  }
}
