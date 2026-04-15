import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/oauth_config.dart';

/// Connexion / inscription via fournisseurs OAuth (Supabase Auth).
abstract final class SocialAuthService {
  /// Ouvre le flux OAuth ; la session arrive via deep link ([SupabaseAuth] + app_links).
  /// Retourne `false` si l’URL d’auth n’a pas pu être ouverte.
  static Future<bool> signInWithOAuth(OAuthProvider provider) async {
    final redirectTo = OauthConfig.redirectUrl;
    if (kDebugMode) {
      debugPrint('OAuth $provider → redirectTo=$redirectTo');
    }
    return Supabase.instance.client.auth.signInWithOAuth(
      provider,
      redirectTo: redirectTo,
    );
  }
}
