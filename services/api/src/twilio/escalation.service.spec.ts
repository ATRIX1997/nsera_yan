import { TrustedContactChannel } from '../mvp/domain/trusted-contact-channel.enum';
import { TripStatus } from '../mvp/domain/trip-status.enum';
import type { TripsRepository } from '../mvp/repositories/trips.repository';
import type { TrustedContactsRepository } from '../mvp/repositories/trusted-contacts.repository';
import { OutboundMessageKind } from './outbound-message-kind';
import { OutboundMessagesRepository } from './outbound-messages.repository';
import { EscalationService } from './escalation.service';
import { TwilioSmsService } from './twilio-sms.service';

describe('EscalationService', () => {
  const trip = {
    id: 't1',
    userId: 'u1',
    destinationId: 'd1',
    safetyMarginMinutes: 5,
    status: TripStatus.ALERT_SENT,
    startedAt: '2026-01-01T00:00:00.000Z',
    metadata: {
      lastKnownPosition: { lat: 48.8566, lng: 2.3522, at: '2026-01-01T01:00:00.000Z' },
    },
  };

  function build(deps: {
    trips?: Partial<TripsRepository>;
    contacts?: Partial<TrustedContactsRepository>;
    outbound?: Partial<OutboundMessagesRepository>;
    twilio?: Partial<TwilioSmsService>;
  }) {
    const trips = {
      findByTripIdInternal: jest.fn().mockResolvedValue(trip),
      ...deps.trips,
    } as unknown as TripsRepository;
    const contacts = {
      findAllByUser: jest.fn().mockResolvedValue([
        {
          id: 'c1',
          name: 'A',
          phoneE164: '+33601020304',
          channel: TrustedContactChannel.SMS,
          createdAt: '',
        },
      ]),
      ...deps.contacts,
    } as unknown as TrustedContactsRepository;
    const outbound = {
      tryInsertQueuedSms: jest.fn().mockResolvedValue({ id: 'om1' }),
      updateAfterSend: jest.fn().mockResolvedValue(undefined),
      ...deps.outbound,
    } as unknown as OutboundMessagesRepository;
    const twilio = {
      sendSms: jest.fn().mockResolvedValue({ ok: true, messageSid: 'SMxx' }),
      ...deps.twilio,
    } as unknown as TwilioSmsService;
    const svc = new EscalationService(trips, contacts, outbound, twilio);
    return { svc, trips, contacts, outbound, twilio };
  }

  it('envoie un SMS par contact sms avec mention position approximative', async () => {
    const { svc, twilio, outbound } = build({});
    await svc.notifyTrustedContactsOnAlertSent('t1');
    expect(outbound.tryInsertQueuedSms).toHaveBeenCalledWith(
      expect.objectContaining({
        tripId: 't1',
        messageKind: OutboundMessageKind.TRIP_EMERGENCY_ALERT,
        recipientE164: '+33601020304',
      }),
    );
    expect(twilio.sendSms).toHaveBeenCalledWith(
      '+33601020304',
      expect.stringContaining('48.8566'),
    );
    expect(outbound.updateAfterSend).toHaveBeenCalledWith('om1', 'sent', 'SMxx');
  });

  it('idempotence : insert duplicate → pas d’appel Twilio', async () => {
    const { svc, twilio, outbound } = build({
      outbound: {
        tryInsertQueuedSms: jest.fn().mockResolvedValue('duplicate'),
      },
    });
    await svc.notifyTrustedContactsOnAlertSent('t1');
    expect(twilio.sendSms).not.toHaveBeenCalled();
  });

  it('deuxième passage complet : pas de second SMS (duplicate)', async () => {
    const tryInsert = jest
      .fn()
      .mockResolvedValueOnce({ id: 'a' })
      .mockResolvedValueOnce('duplicate');
    const { svc, twilio } = build({
      outbound: {
        tryInsertQueuedSms: tryInsert,
        updateAfterSend: jest.fn().mockResolvedValue(undefined),
      },
    });
    await svc.notifyTrustedContactsOnAlertSent('t1');
    await svc.notifyTrustedContactsOnAlertSent('t1');
    expect(twilio.sendSms).toHaveBeenCalledTimes(1);
  });
});
