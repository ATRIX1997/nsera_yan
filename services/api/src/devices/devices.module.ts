import { Module } from '@nestjs/common';
import type { SupabaseClient } from '@supabase/supabase-js';
import { AuthModule } from '../auth/auth.module';
import { SUPABASE_ADMIN_CLIENT } from '../supabase/supabase.constants';
import { DevicesController } from './devices.controller';
import { DevicesService } from './devices.service';
import { FCM_TOKEN_STORE } from './fcm-token-store.token';
import { SupabaseFcmTokensStore } from './supabase-fcm-tokens.store';

@Module({
  imports: [AuthModule],
  controllers: [DevicesController],
  providers: [
    DevicesService,
    {
      provide: FCM_TOKEN_STORE,
      useFactory: (client: SupabaseClient) => new SupabaseFcmTokensStore(client),
      inject: [SUPABASE_ADMIN_CLIENT],
    },
  ],
  exports: [DevicesService, FCM_TOKEN_STORE],
})
export class DevicesModule {}
