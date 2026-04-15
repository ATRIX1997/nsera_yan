import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { ScheduleModule } from '@nestjs/schedule';
import { AiClientModule } from './ai-client/ai-client.module';
import { AuthModule } from './auth/auth.module';
import { DevicesModule } from './devices/devices.module';
import { validateEnv } from './config/env.validation';
import { FavoriteDestinationsModule } from './favorite-destinations/favorite-destinations.module';
import { HealthModule } from './health/health.module';
import { MvpPersistenceModule } from './mvp/mvp-persistence.module';
import { SupabaseModule } from './supabase/supabase.module';
import { TrustedContactsModule } from './trusted-contacts/trusted-contacts.module';
import { TripsModule } from './trips/trips.module';

@Module({
  imports: [
    ScheduleModule.forRoot(),
    ConfigModule.forRoot({
      isGlobal: true,
      validate: validateEnv,
      validationOptions: {
        forbidUnknownValues: false,
      },
    }),
    SupabaseModule,
    MvpPersistenceModule,
    AiClientModule,
    HealthModule,
    AuthModule,
    FavoriteDestinationsModule,
    TrustedContactsModule,
    TripsModule,
    DevicesModule,
  ],
})
export class AppModule {}
