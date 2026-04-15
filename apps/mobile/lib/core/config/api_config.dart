/// Configuration de l’API Nest N'Sera.
///
/// Surcharge en build / run :
/// `flutter run --dart-define=API_BASE_URL=http://localhost:3000`
///
/// Défaut : `10.0.2.2` (émulateur Android → machine hôte). iOS simulateur : souvent `localhost`.
abstract final class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );

  static Duration get connectTimeout => const Duration(seconds: 15);
  static Duration get receiveTimeout => const Duration(seconds: 30);
}
