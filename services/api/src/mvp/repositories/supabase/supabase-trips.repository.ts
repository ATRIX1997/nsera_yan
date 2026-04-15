import { InternalServerErrorException } from '@nestjs/common';
import type { SupabaseClient } from '@supabase/supabase-js';
import { TripStatus } from '../../domain/trip-status.enum';
import { mapTripRow, type TripRow } from '../../mappers/trip-row.mapper';
import type { TripRowPatch } from '../trip-patch.types';
import { CreateTripInput, TripsRepository } from '../trips.repository';

const TRIP_SELECT =
  'id, user_id, destination_id, safety_margin_minutes, status, started_at, expected_arrival_at, closed_at, safety_escalation_deadline_at, metadata';

const ONGOING_STATUSES: TripStatus[] = [
  TripStatus.ACTIVE,
  TripStatus.ALERT_PENDING,
  TripStatus.ALERT_SENT,
];

export class SupabaseTripsRepository implements TripsRepository {
  constructor(private readonly client: SupabaseClient) {}

  async create(userId: string, input: CreateTripInput, initialStatus: TripStatus) {
    const { data, error } = await this.client
      .from('trips')
      .insert({
        user_id: userId,
        destination_id: input.destinationId,
        safety_margin_minutes: input.safetyMarginMinutes,
        status: initialStatus,
        expected_arrival_at: input.expectedArrivalAt,
      })
      .select(TRIP_SELECT)
      .single();
    if (error) {
      throw new InternalServerErrorException(`Supabase trip insert: ${error.message} (${error.code})`);
    }
    return mapTripRow(data as TripRow);
  }

  async findOngoingByUserId(userId: string) {
    const { data, error } = await this.client
      .from('trips')
      .select(TRIP_SELECT)
      .eq('user_id', userId)
      .in('status', ONGOING_STATUSES)
      .order('started_at', { ascending: false })
      .limit(1)
      .maybeSingle();
    if (error) {
      throw new InternalServerErrorException(
        `Supabase trip ongoing: ${error.message} (${error.code})`,
      );
    }
    if (!data) {
      return null;
    }
    return mapTripRow(data as TripRow);
  }

  async findHistoryPage(userId: string, params: { limit: number; offset: number }) {
    const { limit, offset } = params;
    const end = offset + limit - 1;
    const { data, error, count } = await this.client
      .from('trips')
      .select(TRIP_SELECT, { count: 'exact' })
      .eq('user_id', userId)
      .order('started_at', { ascending: false })
      .range(offset, end);
    if (error) {
      throw new InternalServerErrorException(
        `Supabase trips page: ${error.message} (${error.code})`,
      );
    }
    const items = ((data as TripRow[] | null) ?? []).map(mapTripRow);
    return { items, total: count ?? items.length };
  }

  async findById(userId: string, id: string) {
    const { data, error } = await this.client
      .from('trips')
      .select(TRIP_SELECT)
      .eq('user_id', userId)
      .eq('id', id)
      .maybeSingle();
    if (error) {
      throw new InternalServerErrorException(`Supabase trip get: ${error.message} (${error.code})`);
    }
    if (!data) {
      return null;
    }
    return mapTripRow(data as TripRow);
  }

  async findByTripIdInternal(tripId: string) {
    const { data, error } = await this.client
      .from('trips')
      .select(TRIP_SELECT)
      .eq('id', tripId)
      .maybeSingle();
    if (error) {
      throw new InternalServerErrorException(
        `Supabase trip get (internal): ${error.message} (${error.code})`,
      );
    }
    if (!data) {
      return null;
    }
    return mapTripRow(data as TripRow);
  }

  async updateTrip(userId: string, id: string, patch: TripRowPatch) {
    const row: Record<string, unknown> = {};
    if (patch.status !== undefined) {
      row.status = patch.status;
    }
    if (patch.closed_at !== undefined) {
      row.closed_at = patch.closed_at;
    }
    if (patch.safety_escalation_deadline_at !== undefined) {
      row.safety_escalation_deadline_at = patch.safety_escalation_deadline_at;
    }
    if (patch.expected_arrival_at !== undefined) {
      row.expected_arrival_at = patch.expected_arrival_at;
    }
    if (patch.metadata !== undefined) {
      row.metadata = patch.metadata;
    }
    if (Object.keys(row).length === 0) {
      return this.findById(userId, id);
    }
    const { data, error } = await this.client
      .from('trips')
      .update(row)
      .eq('user_id', userId)
      .eq('id', id)
      .select(TRIP_SELECT)
      .maybeSingle();
    if (error) {
      throw new InternalServerErrorException(
        `Supabase trip update: ${error.message} (${error.code})`,
      );
    }
    if (!data) {
      return null;
    }
    return mapTripRow(data as TripRow);
  }

  async updateTripIfStatus(userId: string, id: string, ifStatus: TripStatus, patch: TripRowPatch) {
    const row: Record<string, unknown> = {};
    if (patch.status !== undefined) {
      row.status = patch.status;
    }
    if (patch.closed_at !== undefined) {
      row.closed_at = patch.closed_at;
    }
    if (patch.safety_escalation_deadline_at !== undefined) {
      row.safety_escalation_deadline_at = patch.safety_escalation_deadline_at;
    }
    if (patch.expected_arrival_at !== undefined) {
      row.expected_arrival_at = patch.expected_arrival_at;
    }
    if (patch.metadata !== undefined) {
      row.metadata = patch.metadata;
    }
    if (Object.keys(row).length === 0) {
      return this.findById(userId, id);
    }
    const { data, error } = await this.client
      .from('trips')
      .update(row)
      .eq('user_id', userId)
      .eq('id', id)
      .eq('status', ifStatus)
      .select(TRIP_SELECT)
      .maybeSingle();
    if (error) {
      throw new InternalServerErrorException(
        `Supabase trip conditional update: ${error.message} (${error.code})`,
      );
    }
    if (!data) {
      return null;
    }
    return mapTripRow(data as TripRow);
  }

  async findAllActiveTripsWithEta() {
    const { data, error } = await this.client
      .from('trips')
      .select(TRIP_SELECT)
      .eq('status', TripStatus.ACTIVE)
      .not('expected_arrival_at', 'is', null);
    if (error) {
      throw new InternalServerErrorException(
        `Supabase trips safety scan (active): ${error.message} (${error.code})`,
      );
    }
    return ((data as TripRow[] | null) ?? []).map(mapTripRow);
  }

  async findAlertPendingPastEscalationDeadline(deadlineBeforeOrEqualIso: string) {
    const { data, error } = await this.client
      .from('trips')
      .select(TRIP_SELECT)
      .eq('status', TripStatus.ALERT_PENDING)
      .not('safety_escalation_deadline_at', 'is', null)
      .lte('safety_escalation_deadline_at', deadlineBeforeOrEqualIso);
    if (error) {
      throw new InternalServerErrorException(
        `Supabase trips safety scan (escalation): ${error.message} (${error.code})`,
      );
    }
    return ((data as TripRow[] | null) ?? []).map(mapTripRow);
  }
}
