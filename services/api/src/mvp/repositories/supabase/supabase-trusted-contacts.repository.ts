import { InternalServerErrorException } from '@nestjs/common';
import type { SupabaseClient } from '@supabase/supabase-js';
import { mapTrustedContactRow, type TrustedContactRow } from '../../mappers/trusted-contact-row.mapper';
import {
  CreateTrustedContactInput,
  TrustedContactsRepository,
  UpdateTrustedContactInput,
} from '../trusted-contacts.repository';

const CONTACT_SELECT =
  'id, user_id, display_name, phone_e164, preferred_channel, created_at';

export class SupabaseTrustedContactsRepository implements TrustedContactsRepository {
  constructor(private readonly client: SupabaseClient) {}

  async create(userId: string, input: CreateTrustedContactInput) {
    const { data, error } = await this.client
      .from('trusted_contacts')
      .insert({
        user_id: userId,
        display_name: input.name,
        phone_e164: input.phoneE164,
        preferred_channel: input.channel,
      })
      .select(CONTACT_SELECT)
      .single();
    if (error) {
      throw new InternalServerErrorException(
        `Supabase trusted_contact insert: ${error.message} (${error.code})`,
      );
    }
    return mapTrustedContactRow(data as TrustedContactRow);
  }

  async findAllByUser(userId: string) {
    const { data, error } = await this.client
      .from('trusted_contacts')
      .select(CONTACT_SELECT)
      .eq('user_id', userId)
      .order('created_at', { ascending: false });
    if (error) {
      throw new InternalServerErrorException(
        `Supabase trusted_contacts list: ${error.message} (${error.code})`,
      );
    }
    return ((data as TrustedContactRow[] | null) ?? []).map(mapTrustedContactRow);
  }

  async findById(userId: string, id: string) {
    const { data, error } = await this.client
      .from('trusted_contacts')
      .select(CONTACT_SELECT)
      .eq('user_id', userId)
      .eq('id', id)
      .maybeSingle();
    if (error) {
      throw new InternalServerErrorException(
        `Supabase trusted_contact get: ${error.message} (${error.code})`,
      );
    }
    if (!data) {
      return null;
    }
    return mapTrustedContactRow(data as TrustedContactRow);
  }

  async update(userId: string, id: string, input: UpdateTrustedContactInput) {
    const patch: Record<string, unknown> = {};
    if (input.name !== undefined) {
      patch.display_name = input.name;
    }
    if (input.phoneE164 !== undefined) {
      patch.phone_e164 = input.phoneE164;
    }
    if (input.channel !== undefined) {
      patch.preferred_channel = input.channel;
    }
    if (Object.keys(patch).length === 0) {
      return this.findById(userId, id);
    }
    const { data, error } = await this.client
      .from('trusted_contacts')
      .update(patch)
      .eq('user_id', userId)
      .eq('id', id)
      .select(CONTACT_SELECT)
      .maybeSingle();
    if (error) {
      throw new InternalServerErrorException(
        `Supabase trusted_contact update: ${error.message} (${error.code})`,
      );
    }
    if (!data) {
      return null;
    }
    return mapTrustedContactRow(data as TrustedContactRow);
  }

  async delete(userId: string, id: string): Promise<boolean> {
    const { data, error } = await this.client
      .from('trusted_contacts')
      .delete()
      .eq('user_id', userId)
      .eq('id', id)
      .select('id');
    if (error) {
      throw new InternalServerErrorException(
        `Supabase trusted_contact delete: ${error.message} (${error.code})`,
      );
    }
    return Array.isArray(data) && data.length > 0;
  }
}
