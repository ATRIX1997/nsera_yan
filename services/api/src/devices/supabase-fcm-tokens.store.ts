import { InternalServerErrorException } from '@nestjs/common';
import type { SupabaseClient } from '@supabase/supabase-js';
import type { FcmPlatform, FcmTokenStore } from './fcm-token-store.token';

export class SupabaseFcmTokensStore implements FcmTokenStore {
  constructor(private readonly client: SupabaseClient) {}

  async upsert(
    userId: string,
    token: string,
    platform: FcmPlatform | null | undefined,
  ): Promise<{ token: string; updatedAt: Date }> {
    const updatedAtIso = new Date().toISOString();
    const { data, error } = await this.client
      .from('device_tokens')
      .upsert(
        {
          user_id: userId,
          fcm_token: token,
          platform: platform ?? null,
          updated_at: updatedAtIso,
        },
        { onConflict: 'user_id,fcm_token' },
      )
      .select('fcm_token, updated_at')
      .single();
    if (error) {
      throw new InternalServerErrorException(
        `Supabase device_tokens upsert: ${error.message} (${error.code})`,
      );
    }
    if (!data) {
      throw new InternalServerErrorException('Supabase device_tokens upsert: aucune ligne');
    }
    return {
      token: data.fcm_token as string,
      updatedAt: new Date(data.updated_at as string),
    };
  }

  async deleteToken(userId: string, token: string): Promise<void> {
    const { error } = await this.client
      .from('device_tokens')
      .delete()
      .eq('user_id', userId)
      .eq('fcm_token', token);
    if (error) {
      throw new InternalServerErrorException(
        `Supabase device_tokens delete: ${error.message} (${error.code})`,
      );
    }
  }

  async listFcmTokensByUser(userId: string): Promise<string[]> {
    const { data, error } = await this.client
      .from('device_tokens')
      .select('fcm_token')
      .eq('user_id', userId);
    if (error) {
      throw new InternalServerErrorException(
        `Supabase device_tokens list: ${error.message} (${error.code})`,
      );
    }
    const rows = (data as { fcm_token: string }[] | null) ?? [];
    return rows.map((r) => r.fcm_token);
  }
}
