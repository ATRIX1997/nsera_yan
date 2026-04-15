import { Global, Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { SUPABASE_ADMIN_CLIENT } from './supabase.constants';

/**
 * Client `@supabase/supabase-js` avec `SUPABASE_SERVICE_ROLE_KEY` (serveur uniquement).
 * Les tests e2e remplacent `SUPABASE_ADMIN_CLIENT` par un mock (`test/e2e-mock-supabase.client.ts`).
 */
@Global()
@Module({
  providers: [
    {
      provide: SUPABASE_ADMIN_CLIENT,
      useFactory: (config: ConfigService): SupabaseClient => {
        const url = config.get<string>('SUPABASE_URL')?.trim();
        const key = config.get<string>('SUPABASE_SERVICE_ROLE_KEY')?.trim();
        if (!url || !key) {
          throw new Error(
            'SUPABASE_URL et SUPABASE_SERVICE_ROLE_KEY sont obligatoires pour l’API (client service_role côté serveur uniquement).',
          );
        }
        return createClient(url, key, {
          auth: {
            persistSession: false,
            autoRefreshToken: false,
            detectSessionInUrl: false,
          },
        });
      },
      inject: [ConfigService],
    },
  ],
  exports: [SUPABASE_ADMIN_CLIENT],
})
export class SupabaseModule {}
