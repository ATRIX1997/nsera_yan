import 'package:dio/dio.dart';

/// Message exploitable pour l’utilisateur (Nest / réseau).
String nseraUserFacingApiError(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map) {
      final m = data['message'];
      if (m is String && m.isNotEmpty) {
        return m;
      }
      if (m is List && m.isNotEmpty) {
        return m.first.toString();
      }
    }
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Délai dépassé. Vérifiez votre connexion.';
      case DioExceptionType.connectionError:
        return 'Impossible de joindre le serveur.';
      default:
        break;
    }
    if (error.response?.statusCode == 401) {
      return 'Session expirée. Reconnectez-vous.';
    }
    if (error.response?.statusCode == 404) {
      return 'Ressource introuvable.';
    }
    return error.message?.isNotEmpty == true
        ? error.message!
        : 'Une erreur réseau est survenue.';
  }
  return error.toString();
}
