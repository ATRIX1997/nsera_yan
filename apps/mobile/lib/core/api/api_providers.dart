import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/api_config.dart';
import 'auth_token_provider.dart';
import 'nsera_api_client.dart';

/// URL de base exposée pour les tests ou UI debug (évite de dupliquer la constante).
final apiBaseUrlProvider = Provider<String>((ref) => ApiConfig.baseUrl);

/// Client HTTP Dio partagé ; en-tête `Authorization` si [authTokenProvider] est renseigné.
final dioProvider = Provider<Dio>((ref) {
  ref.watch(authTokenProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: <String, dynamic>{
        Headers.acceptHeader: Headers.jsonContentType,
        Headers.contentTypeHeader: Headers.jsonContentType,
      },
    ),
  );
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = ref.read(authTokenProvider);
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

final nseraApiClientProvider = Provider<NseraApiClient>((ref) {
  return NseraApiClient(ref.watch(dioProvider));
});
