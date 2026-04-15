export const FCM_TOKEN_STORE = Symbol('FCM_TOKEN_STORE');

export type FcmPlatform = 'android' | 'ios' | 'web';

export interface FcmTokenStore {
  upsert(
    userId: string,
    token: string,
    platform: FcmPlatform | null | undefined,
  ): Promise<{ token: string; updatedAt: Date }>;

  deleteToken(userId: string, token: string): Promise<void>;

  listFcmTokensByUser(userId: string): Promise<string[]>;
}
