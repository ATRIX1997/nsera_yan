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
import { TwilioSmsService } from './twilio-sms.service';

/**
 * SMS de réassurance aux contacts (canal `sms`) lorsque le trajet est complété (API / équivalent géofence côté client).
 */
@Injectable()
export class ArrivalReassuranceSmsService {
  private readonly log = new Logger(ArrivalReassuranceSmsService.name);

  constructor(
    @Inject(TRIPS_REPOSITORY) private readonly trips: TripsRepository,
    @Inject(TRUSTED_CONTACTS_REPOSITORY) private readonly contacts: TrustedContactsRepository,
    private readonly outbound: OutboundMessagesRepository,
    private readonly twilio: TwilioSmsService,
  ) {}

  async notifyTrustedContactsOnTripCompleted(tripId: string): Promise<void> {
    try {
      const trip = await this.trips.findByTripIdInternal(tripId);
      if (!trip) {
        return;
      }
      const list = await this.contacts.findAllByUser(trip.userId);
      const smsTargets = list.filter((c) => c.channel === TrustedContactChannel.SMS);
      if (smsTargets.length === 0) {
        return;
      }
      const body =
        "[N'Sera] La personne suivie a indiqué être arrivée à destination. Fin du trajet suivi.";
      for (const c of smsTargets) {
        const queued = await this.outbound.tryInsertQueuedSms({
          tripId,
          messageKind: OutboundMessageKind.ARRIVAL_REASSURANCE,
          recipientE164: c.phoneE164,
          body,
        });
        if (queued === 'duplicate') {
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
      this.log.warn(`Réassurance arrivée trip ${tripId}: ${e}`);
    }
  }
}
