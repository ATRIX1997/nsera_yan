import { Inject, Injectable, Logger } from '@nestjs/common';
import type { FcmTokenStore } from '../devices/fcm-token-store.token';
import { FCM_TOKEN_STORE } from '../devices/fcm-token-store.token';
import { FcmSenderService } from './fcm-sender.service';

/**
 * Push utilisateur lors du passage en `alert_pending` (safety timer ou PATCH).
 */
@Injectable()
export class TripSafetyPushNotifier {
  private readonly log = new Logger(TripSafetyPushNotifier.name);

  constructor(
    @Inject(FCM_TOKEN_STORE) private readonly fcmTokens: FcmTokenStore,
    private readonly fcm: FcmSenderService,
  ) {}

  async notifyCheckInForAlertPending(userId: string, tripId: string): Promise<void> {
    try {
      const tokens = await this.fcmTokens.listFcmTokensByUser(userId);
      await this.fcm.sendSafetyCheckIn(tokens, tripId);
    } catch (e) {
      this.log.warn(`notifyCheckInForAlertPending: ${e}`);
    }
  }
}
