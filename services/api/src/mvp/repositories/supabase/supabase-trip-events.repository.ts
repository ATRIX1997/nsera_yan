import { InternalServerErrorException } from '@nestjs/common';
import type { SupabaseClient } from '@supabase/supabase-js';
import { TripEventsRepository } from '../trip-events.repository';

/**
 * Journal `trip_events` ; colonne SQL `"type"` (événement métier texte).
 */
export class SupabaseTripEventsRepository implements TripEventsRepository {
  constructor(private readonly client: SupabaseClient) {}

  async append(tripId: string, eventType: string, payload: Record<string, unknown>): Promise<void> {
    const { error } = await this.client.from('trip_events').insert({
      trip_id: tripId,
      type: eventType,
      payload,
    });
    if (error) {
      throw new InternalServerErrorException(
        `Supabase trip_events insert: ${error.message} (${error.code})`,
      );
    }
  }
}
