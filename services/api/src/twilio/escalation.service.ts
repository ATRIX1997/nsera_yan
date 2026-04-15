import { Inject, Injectable, Logger } from '@nestjs/common';
import { TrustedContactChannel } from '../mvp/domain/trusted-contact-channel.enum';
import {
  TRIPS_REPOSITORY,
  TRUSTED_CONTACTS_REPOSITORY,
} from '../mvp/repositories/repository.tokens';
import type { TripsRepository } from '../mvp/repositories/trips.repository';
import type { TrustedContactsRepository } from '../mvp/repositories/trusted-contacts.repository';
import { OutboundMessageKind } from './outbound-message-kind';
import { OutboundMessagesRepository } from './outbound-messages.repository';
import { describeLastKnownPositionForSms } from './trip-metadata-position';
import { TwilioSmsService } from './twilio-sms.service';

/**
 * Escalade safety timer : trajet en `alert_sent` → SMS aux contacts de confiance (canal `sms` uniquement en MVP).
 * Idempotence : index unique (trajet, destinataire, `trip_emergency_alert`).
 */
@Injectable()
export class EscalationService {
  private readonly log = new Logger(EscalationService.name);

  constructor(
    @Inject(TRIPS_REPOSITORY) private readonly trips: TripsRepository,
    @Inject(TRUSTED_CONTACTS_REPOSITORY) private readonly contacts: TrustedContactsRepository,
    private readonly outbound: OutboundMessagesRepository,
    private readonly twilio: TwilioSmsService,
  ) {}

  async notifyTrustedContactsOnAlertSent(tripId: string): Promise<void> {
    try {
      const trip = await this.trips.findByTripIdInternal(tripId);
      if (!trip) {
        this.log.warn(`Escalade: trajet ${tripId} introuvable`);
        return;
      }
      const list = await this.contacts.findAllByUser(trip.userId);
      const smsTargets = list.filter((c) => c.channel === TrustedContactChannel.SMS);
      if (smsTargets.length === 0) {
        this.log.log(`Escalade trip ${tripId}: aucun contact canal sms`);
        return;
      }
      const pos = describeLastKnownPositionForSms(trip);
      const body = `[N'Sera] Alerte : le trajet suivi nécessite peut-être une attention.${pos} Merci de prendre contact si besoin.`;
      for (const c of smsTargets) {
        const queued = await this.outbound.tryInsertQueuedSms({
          tripId,
          messageKind: OutboundMessageKind.TRIP_EMERGENCY_ALERT,
          recipientE164: c.phoneE164,
          body,
        });
        if (queued === 'duplicate') {
          this.log.debug(`Escalade: déjà envoyé à ${c.phoneE164} pour trip ${tripId}`);
          continue;
        }
        const send = await this.twilio.sendSms(c.phoneE164, body);
        if (send.ok) {
          await this.outbound.updateAfterSend(queued.id, 'sent', send.messageSid);
        } else {
          await this.outbound.updateAfterSend(queued.id, 'failed');
        }
      }
    } catch (e) {
      this.log.warn(`Escalade SMS trip ${tripId}: ${e}`);
    }
  }
}
