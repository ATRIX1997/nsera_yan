import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

/// Initialise le client Supabase (auth PKCE, refresh auto, persistance session, deep links).
///
/// À appeler une seule fois après [loadNseraDotEnv] et lorsque [SupabaseConfig.isConfigured]
/// et [SupabaseConfig.invalidFormatReason] sont OK.
Future<void> initializeNseraSupabase() async {
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
    authOptions: const FlutterAuthClientOptions(
      autoRefreshToken: true,
      detectSessionInUri: true,
    ),
  );

  if (kDebugMode) {
    final host = Uri.parse(SupabaseConfig.url).host;
    final session = Supabase.instance.client.auth.currentSession;
    debugPrint(
      "Supabase: client prêt (hôte=$host, session restaurée=${session != null}).",
    );
  }
}
