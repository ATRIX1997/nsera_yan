import { InternalServerErrorException } from '@nestjs/common';
import type { SupabaseClient } from '@supabase/supabase-js';
import {
  type DestinationViewRow,
  mapFavoriteDestinationViewRow,
} from '../../mappers/favorite-destination-row.mapper';
import {
  CreateFavoriteDestinationInput,
  FavoriteDestinationsRepository,
  UpdateFavoriteDestinationInput,
} from '../favorite-destinations.repository';

/**
 * Géolocalisation : lecture via la vue `v_destinations_latlng` ; écriture via RPC PostGIS
 * `nsera_destination_insert` / `nsera_destination_update` (migration `20260405170000_*`).
 */
export class SupabaseFavoriteDestinationsRepository implements FavoriteDestinationsRepository {
  constructor(private readonly client: SupabaseClient) {}

  async create(userId: string, input: CreateFavoriteDestinationInput) {
    const { data, error } = await this.client.rpc('nsera_destination_insert', {
      p_user_id: userId,
      p_name: input.name,
      p_lng: input.lng,
      p_lat: input.lat,
      p_address_text: input.addressText ?? null,
    });
    if (error) {
      throw new InternalServerErrorException(
        `Supabase nsera_destination_insert: ${error.message} (${error.code})`,
      );
    }
    const row = (Array.isArray(data) ? data[0] : data) as DestinationViewRow | undefined;
    if (!row) {
      throw new InternalServerErrorException('Supabase nsera_destination_insert: aucune ligne');
    }
    return mapFavoriteDestinationViewRow(row);
  }

  async findAllByUser(userId: string) {
    const { data, error } = await this.client
      .from('v_destinations_latlng')
      .select('id, user_id, name, address_text, lng, lat, created_at')
      .eq('user_id', userId)
      .order('created_at', { ascending: false });
    if (error) {
      throw new InternalServerErrorException(
        `Supabase destinations list: ${error.message} (${error.code})`,
      );
    }
    return ((data as DestinationViewRow[] | null) ?? []).map(mapFavoriteDestinationViewRow);
  }

  async findById(userId: string, id: string) {
    const { data, error } = await this.client
      .from('v_destinations_latlng')
      .select('id, user_id, name, address_text, lng, lat, created_at')
      .eq('user_id', userId)
      .eq('id', id)
      .maybeSingle();
    if (error) {
      throw new InternalServerErrorException(
        `Supabase destination get: ${error.message} (${error.code})`,
      );
    }
    if (!data) {
      return null;
    }
    return mapFavoriteDestinationViewRow(data as DestinationViewRow);
  }

  async update(userId: string, id: string, input: UpdateFavoriteDestinationInput) {
    const existing = await this.findById(userId, id);
    if (!existing) {
      return null;
    }
    const name = input.name !== undefined ? input.name : existing.name;
    const lat = input.lat !== undefined ? input.lat : existing.lat;
    const lng = input.lng !== undefined ? input.lng : existing.lng;
    const addressText =
      input.addressText !== undefined ? input.addressText : (existing.addressText ?? null);
    const { data, error } = await this.client.rpc('nsera_destination_update', {
      p_user_id: userId,
      p_id: id,
      p_name: name,
      p_lng: lng,
      p_lat: lat,
      p_address_text: addressText,
    });
    if (error) {
      throw new InternalServerErrorException(
        `Supabase nsera_destination_update: ${error.message} (${error.code})`,
      );
    }
    const row = (Array.isArray(data) ? data[0] : data) as DestinationViewRow | undefined;
    if (!row) {
      return null;
    }
    return mapFavoriteDestinationViewRow(row);
  }

  async delete(userId: string, id: string): Promise<boolean> {
    const { data, error } = await this.client
      .from('destinations')
      .delete()
      .eq('user_id', userId)
      .eq('id', id)
      .select('id');
    if (error) {
      throw new InternalServerErrorException(
        `Supabase destination delete: ${error.message} (${error.code})`,
      );
    }
    return Array.isArray(data) && data.length > 0;
  }
}
