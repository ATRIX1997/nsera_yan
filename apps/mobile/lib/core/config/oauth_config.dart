import 'package:flutter_dotenv/flutter_dotenv.dart';

/// URL de retour OAuth (doit être **identique** dans Supabase → Authentication → URL Configuration → Redirect URLs).
///
/// Android : `AndroidManifest` intent-filter (scheme + host).
/// iOS : `CFBundleURLTypes` avec le même scheme.
abstract final class OauthConfig {
  /// Défaut aligné sur `applicationId` Android : `com.nsera.nsera_mobile`.
  static const String defaultRedirectUrl = 'com.nsera.nsera_mobile://oauth-callback';

  static String get redirectUrl {
    const fromDefine = String.fromEnvironment('OAUTH_REDIRECT_URL', defaultValue: '');
    if (fromDefine.isNotEmpty) {
      return fromDefine.trim();
    }
    return dotenv.maybeGet('OAUTH_REDIRECT_URL')?.trim().isNotEmpty == true
        ? dotenv.maybeGet('OAUTH_REDIRECT_URL')!.trim()
        : defaultRedirectUrl;
  }
}
