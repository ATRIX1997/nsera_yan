import { SystemClock, type Clock } from '../common/clock';
import { TripStatus } from '../mvp/domain/trip-status.enum';
import type { TripEventsRepository } from '../mvp/repositories/trip-events.repository';
import type { TripsRepository } from '../mvp/repositories/trips.repository';
import { TripEventType } from './trip-event-types';
import { SafetyTimerService } from './safety-timer.service';
import { TripSafetyPushNotifier } from '../notifications/trip-safety-push.notifier';
import { EscalationService } from '../twilio/escalation.service';

describe('SafetyTimerService', () => {
  const fixed = new Date('2026-06-15T14:00:00.000Z');

  class MutableClock implements Clock {
    constructor(private t: Date) {}
    now(): Date {
      return new Date(this.t);
    }
    setTime(d: Date) {
      this.t = d;
    }
  }

  function svc(deps: {
    trips?: Partial<TripsRepository>;
    events?: Partial<TripEventsRepository>;
    escalation?: Partial<EscalationService>;
    safetyPush?: Partial<TripSafetyPushNotifier>;
    clock?: MutableClock;
  }) {
    const clock = deps.clock ?? new MutableClock(fixed);
    const trips = {
      findAllActiveTripsWithEta: jest.fn().mockResolvedValue([]),
      findAlertPendingPastEscalationDeadline: jest.fn().mockResolvedValue([]),
      findById: jest.fn(),
      updateTripIfStatus: jest.fn(),
      ...deps.trips,
    } as TripsRepository;
    const tripEvents = {
      append: jest.fn().mockResolvedValue(undefined),
      ...deps.events,
    } as TripEventsRepository;
    const escalation = {
      notifyTrustedContactsOnAlertSent: jest.fn().mockResolvedValue(undefined),
      ...deps.escalation,
    } as EscalationService;
    const safetyPush = {
      notifyCheckInForAlertPending: jest.fn().mockResolvedValue(undefined),
      ...deps.safetyPush,
    } as TripSafetyPushNotifier;
    const service = new SafetyTimerService(
      trips,
      tripEvents,
      clock,
      escalation,
      safetyPush,
    );
    return { service, trips, tripEvents, escalation, safetyPush, clock };
  }

  const tripActive = {
    id: 't1',
    userId: 'u1',
    destinationId: 'd1',
    safetyMarginMinutes: 30,
    status: TripStatus.ACTIVE,
    startedAt: '2026-06-15T12:00:00.000Z',
    expectedArrivalAt: '2026-06-15T13:00:00.000Z',
    metadata: {},
  };

  it('processEtaMisses : active dépassé → alert_pending + deadline +2 min + eta_missed', async () => {
    const after = {
      ...tripActive,
      status: TripStatus.ALERT_PENDING,
      safetyEscalationDeadlineAt: '2026-06-15T14:02:00.000Z',
    };
    const { service, trips, tripEvents, safetyPush, clock } = svc({
      trips: {
        findAllActiveTripsWithEta: jest.fn().mockResolvedValue([tripActive]),
        updateTripIfStatus: jest.fn().mockResolvedValue(after),
      },
    });
    clock.setTime(new Date('2026-06-15T14:00:00.000Z'));
    await service.processEtaMisses();
    expect(safetyPush.notifyCheckInForAlertPending).toHaveBeenCalledWith('u1', 't1');
    expect(trips.updateTripIfStatus).toHaveBeenCalledWith(
      'u1',
      't1',
      TripStatus.ACTIVE,
      expect.objectContaining({
        status: TripStatus.ALERT_PENDING,
        safety_escalation_deadline_at: '2026-06-15T14:02:00.000Z',
      }),
    );
    expect(tripEvents.append).toHaveBeenCalledWith('t1', TripEventType.ETA_MISSED, expect.any(Object));
  });

  it('processEtaMisses : pas de promotion si dans la marge', async () => {
    const { service, trips, clock } = svc({});
    clock.setTime(new Date('2026-06-15T13:29:00.000Z'));
    (trips.findAllActiveTripsWithEta as jest.Mock).mockResolvedValue([tripActive]);
    await service.processEtaMisses();
    expect(trips.updateTripIfStatus).not.toHaveBeenCalled();
  });

  it('processEscalations : après 120s sans ack → alert_sent + événement + file sortante', async () => {
    const pending = {
      ...tripActive,
      status: TripStatus.ALERT_PENDING,
      expectedArrivalAt: '2026-06-15T13:00:00.000Z',
      safetyEscalationDeadlineAt: '2026-06-15T14:02:00.000Z',
    };
    const sent = {
      ...pending,
      status: TripStatus.ALERT_SENT,
      safetyEscalationDeadlineAt: undefined,
    };
    const clock = new MutableClock(new Date('2026-06-15T14:02:00.000Z'));
    const { service, trips, tripEvents, escalation } = svc({
      clock,
      trips: {
        findAlertPendingPastEscalationDeadline: jest
          .fn()
          .mockResolvedValueOnce([pending])
          .mockResolvedValue([]),
        updateTripIfStatus: jest.fn().mockResolvedValue(sent),
      },
    });
    await service.processEscalations();
    expect(trips.updateTripIfStatus).toHaveBeenCalledWith(
      'u1',
      't1',
      TripStatus.ALERT_PENDING,
      expect.objectContaining({
        status: TripStatus.ALERT_SENT,
        safety_escalation_deadline_at: null,
      }),
    );
    expect(tripEvents.append).toHaveBeenCalledWith(
      't1',
      TripEventType.ESCALATION_ALERT_SENT,
      expect.any(Object),
    );
    expect(escalation.notifyTrustedContactsOnAlertSent).toHaveBeenCalledWith('t1');
  });

  it('processEscalations : rien si deadline pas encore atteinte', async () => {
    const pending = {
      ...tripActive,
      status: TripStatus.ALERT_PENDING,
      safetyEscalationDeadlineAt: '2026-06-15T14:02:00.000Z',
    };
    const clock = new MutableClock(new Date('2026-06-15T14:01:59.000Z'));
    const { service, trips } = svc({
      clock,
      trips: {
        findAlertPendingPastEscalationDeadline: jest.fn().mockResolvedValue([]),
      },
    });
    await service.processEscalations();
    expect(trips.updateTripIfStatus).not.toHaveBeenCalled();
  });

  it('processEscalations : jest fake timers + SystemClock (≥ 120s après alert_pending)', async () => {
    jest.useFakeTimers();
    jest.setSystemTime(new Date('2026-06-15T14:02:00.000Z').getTime());
    const pending = {
      ...tripActive,
      status: TripStatus.ALERT_PENDING,
      expectedArrivalAt: '2026-06-15T13:00:00.000Z',
      safetyEscalationDeadlineAt: '2026-06-15T14:02:00.000Z',
    };
    const sent = { ...pending, status: TripStatus.ALERT_SENT, safetyEscalationDeadlineAt: undefined };
    const trips = {
      findAllActiveTripsWithEta: jest.fn().mockResolvedValue([]),
      findAlertPendingPastEscalationDeadline: jest.fn().mockResolvedValue([pending]),
      findById: jest.fn(),
      updateTripIfStatus: jest.fn().mockResolvedValue(sent),
    } as unknown as TripsRepository;
    const tripEvents = { append: jest.fn().mockResolvedValue(undefined) } as unknown as TripEventsRepository;
    const escalation = {
      notifyTrustedContactsOnAlertSent: jest.fn().mockResolvedValue(undefined),
    } as unknown as EscalationService;
    const safetyPush = {
      notifyCheckInForAlertPending: jest.fn().mockResolvedValue(undefined),
    } as unknown as TripSafetyPushNotifier;
    const service = new SafetyTimerService(
      trips,
      tripEvents,
      new SystemClock(),
      escalation,
      safetyPush,
    );
    await service.processEscalations();
    expect(trips.findAlertPendingPastEscalationDeadline).toHaveBeenCalledWith(
      '2026-06-15T14:02:00.000Z',
    );
    expect(trips.updateTripIfStatus).toHaveBeenCalled();
    jest.useRealTimers();
  });
});
