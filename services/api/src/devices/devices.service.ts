import { Inject, Injectable } from '@nestjs/common';
import { FCM_TOKEN_STORE } from './fcm-token-store.token';
import type { FcmTokenStore } from './fcm-token-store.token';
import type { FcmPlatformDto } from './dto/register-fcm-token.dto';

@Injectable()
export class DevicesService {
  constructor(@Inject(FCM_TOKEN_STORE) private readonly fcmTokens: FcmTokenStore) {}

  async registerFcmToken(userId: string, token: string, platform?: FcmPlatformDto) {
    const row = await this.fcmTokens.upsert(userId, token, platform ?? null);
    return {
      ok: true as const,
      updatedAt: row.updatedAt.toISOString(),
    };
  }

  async unregisterFcmToken(userId: string, token: string): Promise<void> {
    await this.fcmTokens.deleteToken(userId, token);
  }
}
