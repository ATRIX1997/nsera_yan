import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as admin from 'firebase-admin';

/**
 * Envoi FCM via Firebase Admin si `GOOGLE_APPLICATION_CREDENTIALS` est défini ;
 * sinon log uniquement (MVP / dev sans compte service).
 */
@Injectable()
export class FcmSenderService implements OnModuleInit {
  private readonly log = new Logger(FcmSenderService.name);
  private messaging: admin.messaging.Messaging | null = null;

  constructor(private readonly config: ConfigService) {}

  onModuleInit(): void {
    const credPath = this.config.get<string>('GOOGLE_APPLICATION_CREDENTIALS');
    if (!credPath || credPath.trim() === '') {
      this.log.warn(
        'GOOGLE_APPLICATION_CREDENTIALS absent — push FCM désactivé (log stub uniquement).',
      );
      return;
    }
    try {
      if (admin.apps.length === 0) {
        admin.initializeApp({
          credential: admin.credential.applicationDefault(),
        });
      }
      this.messaging = admin.messaging();
      this.log.log('Firebase Admin initialisé pour FCM.');
    } catch (e) {
      this.log.warn(`Firebase Admin init impossible (FCM stub): ${e}`);
    }
  }

  /**
   * Notification + payload data pour ouverture / traitement côté mobile.
   */
  async sendSafetyCheckIn(tokens: string[], tripId: string): Promise<void> {
    if (tokens.length === 0) {
      this.log.debug(`FCM: aucun device_token pour envoi safety (trip ${tripId})`);
      return;
    }
    if (!this.messaging) {
      this.log.log(
        `FCM [stub] trip_check_in tripId=${tripId} tokens=${tokens.length} — Êtes-vous bien arrivé ?`,
      );
      return;
    }
    try {
      const res = await this.messaging.sendEachForMulticast({
        tokens,
        notification: {
          title: 'N\'Sera',
          body: 'Êtes-vous bien arrivé ?',
        },
        data: {
          type: 'trip_check_in',
          tripId,
        },
        android: { priority: 'high' as const },
        apns: {
          payload: {
            aps: {
              sound: 'default',
            },
          },
        },
      });
      if (res.failureCount > 0) {
        this.log.warn(`FCM: ${res.failureCount} échec(s) sur ${tokens.length} envoi(s)`);
      }
    } catch (e) {
      this.log.warn(`FCM sendEachForMulticast: ${e}`);
    }
  }
}
