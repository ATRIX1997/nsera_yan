import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Charge `assets/.env` (déclaré dans pubspec) puis, en secours sur desktop,
/// `.env` à la racine du package si présent (dev local).
Future<void> loadNseraDotEnv() async {
  try {
    await dotenv.load(fileName: 'assets/.env');
    return;
  } catch (_) {
    // Asset absent ou illisible : tenter le fichier à la racine (ex. `flutter run` depuis apps/mobile).
  }

  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // Uniquement dart-define alors.
  }
}
