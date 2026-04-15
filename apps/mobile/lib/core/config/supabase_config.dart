import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Configuration Supabase (auth + client).
///
/// Priorité : `--dart-define=SUPABASE_URL=...` puis `.env` ([loadNseraDotEnv]).
abstract final class SupabaseConfig {
  static String get url {
    const fromDefine = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
    if (fromDefine.isNotEmpty) {
      return fromDefine.trim();
    }
    return dotenv.maybeGet('SUPABASE_URL')?.trim() ?? '';
  }

  static String get anonKey {
    const fromDefine = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');
    if (fromDefine.isNotEmpty) {
      return fromDefine.trim();
    }
    return dotenv.maybeGet('SUPABASE_ANON_KEY')?.trim() ?? '';
  }

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  /// Si [isConfigured] est vrai mais URL / clé manifestement invalides (évite un client « connecté » à un mauvais endpoint).
  static String? get invalidFormatReason {
    if (!isConfigured) {
      return null;
    }
    final parsed = Uri.tryParse(url);
    if (parsed == null || !parsed.hasScheme || !parsed.hasAuthority) {
      return 'SUPABASE_URL n’est pas une URL valide.';
    }
    const devHosts = {'localhost', '127.0.0.1', '10.0.2.2'};
    final okHttpDev = parsed.scheme == 'http' && devHosts.contains(parsed.host);
    if (parsed.scheme != 'https' && !okHttpDev) {
      return 'SUPABASE_URL doit être en https (ou http uniquement pour localhost / 127.0.0.1 / 10.0.2.2 en dev).';
    }
    if (anonKey.length < 20) {
      return 'SUPABASE_ANON_KEY semble invalide (trop courte). Vérifiez la clé anon du tableau de bord Supabase.';
    }
    return null;
  }
}
