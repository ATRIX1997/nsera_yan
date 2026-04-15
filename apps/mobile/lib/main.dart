import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import 'app/nsera_app.dart';
import 'core/bootstrap/location_stack_bootstrap.dart';
import 'core/bootstrap/supabase_bootstrap.dart';
import 'core/config/env_bootstrap.dart';
import 'core/config/supabase_config.dart';
import 'core/firebase/firebase_bootstrap.dart';
import 'core/firebase/fcm_token_sync.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadNseraDotEnv();

  if (!SupabaseConfig.isConfigured) {
    runApp(const _SupabaseConfigMissingApp());
    return;
  }

  final formatIssue = SupabaseConfig.invalidFormatReason;
  if (formatIssue != null) {
    runApp(_SupabaseConfigMissingApp(configurationError: formatIssue));
    return;
  }

  try {
    await initializeNseraSupabase();
  } catch (e, st) {
    debugPrint('Supabase.initialize a échoué : $e\n$st');
    runApp(_SupabaseConfigMissingApp(configurationError: 'Initialisation Supabase impossible : $e'));
    return;
  }

  await bootstrapFirebaseCoreAndMessaging();
  await Isar.initializeIsarCore(download: true);
  await bootstrapLocationStack();
  runApp(
    const ProviderScope(
      child: FcmLifecycle(
        child: NseraApp(),
      ),
    ),
  );
}

/// Affiché si la config Supabase est absente, invalide ou si [initializeNseraSupabase] échoue.
class _SupabaseConfigMissingApp extends StatelessWidget {
  const _SupabaseConfigMissingApp({this.configurationError});

  /// Erreur de format, d’init SDK, etc. Si null : message « variables manquantes ».
  final String? configurationError;

  @override
  Widget build(BuildContext context) {
    final error = configurationError;
    return MaterialApp(
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  error == null ? 'Configuration Supabase manquante' : 'Configuration Supabase invalide',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                if (error != null) ...[
                  Text(error),
                  const SizedBox(height: 16),
                ],
                if (error == null)
                  const Text(
                    'Définissez SUPABASE_URL et SUPABASE_ANON_KEY pour lancer l’app.',
                  ),
                if (error == null) const SizedBox(height: 12),
                const Text(
                  'Options :',
                ),
                const SizedBox(height: 8),
                const Text(
                  '• Fichier `assets/.env` (recommandé) : copiez depuis `.env.example` et renseignez les clés.\n'
                  '• Ou `.env` à la racine du package apps/mobile.\n'
                  '• Ou : flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
