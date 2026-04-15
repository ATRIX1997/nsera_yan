/**
 * Exécuté avant chaque fichier e2e : variables minimales pour `ConfigModule.validate`
 * et pour `JwtSupabaseAuthGuard` (secret HS256 des JWT de test).
 */
process.env.SUPABASE_URL = process.env.SUPABASE_URL || 'https://e2e-test.supabase.co';
process.env.SUPABASE_SERVICE_ROLE_KEY =
  process.env.SUPABASE_SERVICE_ROLE_KEY ||
  'e2e-service-role-key_____________________________';
process.env.SUPABASE_JWT_SECRET =
  process.env.SUPABASE_JWT_SECRET || 'e2e-jwt-secret-for-nsera-api-tests-32+';
process.env.NSERA_SAFETY_CRON_ENABLED = process.env.NSERA_SAFETY_CRON_ENABLED ?? 'false';
