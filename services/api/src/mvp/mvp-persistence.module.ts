import { Global, Module } from '@nestjs/common';
import type { SupabaseClient } from '@supabase/supabase-js';
import { SUPABASE_ADMIN_CLIENT } from '../supabase/supabase.constants';
import { SupabaseFavoriteDestinationsRepository } from './repositories/supabase/supabase-favorite-destinations.repository';
import { SupabaseTripEventsRepository } from './repositories/supabase/supabase-trip-events.repository';
import { SupabaseTrustedContactsRepository } from './repositories/supabase/supabase-trusted-contacts.repository';
import { SupabaseTripsRepository } from './repositories/supabase/supabase-trips.repository';
import {
  FAVORITE_DESTINATIONS_REPOSITORY,
  TRIP_EVENTS_REPOSITORY,
  TRIPS_REPOSITORY,
  TRUSTED_CONTACTS_REPOSITORY,
} from './repositories/repository.tokens';

@Global()
@Module({
  providers: [
    {
      provide: FAVORITE_DESTINATIONS_REPOSITORY,
      useFactory: (client: SupabaseClient) => new SupabaseFavoriteDestinationsRepository(client),
      inject: [SUPABASE_ADMIN_CLIENT],
    },
    {
      provide: TRUSTED_CONTACTS_REPOSITORY,
      useFactory: (client: SupabaseClient) => new SupabaseTrustedContactsRepository(client),
      inject: [SUPABASE_ADMIN_CLIENT],
    },
    {
      provide: TRIPS_REPOSITORY,
      useFactory: (client: SupabaseClient) => new SupabaseTripsRepository(client),
      inject: [SUPABASE_ADMIN_CLIENT],
    },
    {
      provide: TRIP_EVENTS_REPOSITORY,
      useFactory: (client: SupabaseClient) => new SupabaseTripEventsRepository(client),
      inject: [SUPABASE_ADMIN_CLIENT],
    },
  ],
  exports: [
    FAVORITE_DESTINATIONS_REPOSITORY,
    TRUSTED_CONTACTS_REPOSITORY,
    TRIPS_REPOSITORY,
    TRIP_EVENTS_REPOSITORY,
  ],
})
export class MvpPersistenceModule {}
