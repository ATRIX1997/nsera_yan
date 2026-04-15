import {
  BadRequestException,
  ConflictException,
  NotFoundException,
} from '@nestjs/common';
import type { Clock } from '../common/clock';
import { TripStatus } from '../mvp/domain/trip-status.enum';
import type { FavoriteDestinationsRepository } from '../mvp/repositories/favorite-destinations.repository';
import type { TripEventsRepository } from '../mvp/repositories/trip-events.repository';
import type { TripsRepository } from '../mvp/repositories/trips.repository';
import { AckArrivalOutcome } from './dto/ack-arrival.dto';
import { TripEventType } from './trip-event-types';
import { TripPatchAction } from './trip-patch-action.enum';
import { SafetyTimerService } from './safety-timer.service';
import { TripStateService } from './trip-state.service';
import { TripsEtaService } from './trips-eta.service';
import { TripsService } from './trips.service';
import { TripSafetyPushNotifier } from '../notifications/trip-safety-push.notifier';
import { ArrivalReassuranceSmsService } from '../twilio/arrival-reassurance-sms.service';
import { EscalationService } from '../twilio/escalation.service';

describe('TripsService (cycle de vie)', () => {
  const dest = { id: 'd1', lat: 1, lng: 2 } as Awaited<ReturnType<FavoriteDestinationsRepository['findById']>>;

  const baseTrip = {
    id: 't1',
    userId: 'u1',
    destinationId: 'd1',
    safetyMarginMinutes: 10,
    status: TripStatus.ACTIVE,
    startedAt: '2026-01-01T00:00:00.000Z',
    expectedArrivalAt: '2026-01-01T01:00:00.000Z',
    metadata: {},
  };

  function buildService(deps: {
    trips?: Partial<TripsRepository>;
    destinations?: Partial<FavoriteDestinationsRepository>;
    events?: Partial<TripEventsRepository>;
    eta?: Partial<TripsEtaService>;
    safety?: Partial<SafetyTimerService>;
    safetyPush?: Partial<TripSafetyPushNotifier>;
    arrivalReassurance?: Partial<ArrivalReassuranceSmsService>;
    escalation?: Partial<EscalationService>;
    clock?: Partial<Clock>;
  }) {
    const trips = {
      findOngoingByUserId: jest.fn().mockResolvedValue(null),
      create: jest.fn().mockResolvedValue(baseTrip),
      findById: jest.fn(),
      findHistoryPage: jest.fn(),
      updateTrip: jest.fn(),
      findAllActiveTripsWithEta: jest.fn(),
      findAlertPendingPastEscalationDeadline: jest.fn(),
      updateTripIfStatus: jest.fn(),
      ...deps.trips,
    } as unknown as TripsRepository;
    const destinations = {
      findById: jest.fn().mockResolvedValue(dest),
      ...deps.destinations,
    } as FavoriteDestinationsRepository;
    const tripEvents = {
      append: jest.fn().mockResolvedValue(undefined),
      ...deps.events,
    } as TripEventsRepository;
    const eta = {
      computeExpectedArrivalAtIso: jest.fn().mockResolvedValue('2026-01-01T01:00:00.000Z'),
      ...deps.eta,
    } as TripsEtaService;
    const safety = {
      refreshTripSafetyState: jest.fn().mockImplementation(async (uid: string, id: string) => ({
        ...baseTrip,
        userId: uid,
        id,
      })),
      isPastEtaDeadline: jest.fn(),
      ...deps.safety,
    } as unknown as SafetyTimerService;
    const clock = {
      now: jest.fn(() => new Date('2026-01-01T12:00:00.000Z')),
      ...deps.clock,
    } as Clock;
    const safetyPush = {
      notifyCheckInForAlertPending: jest.fn().mockResolvedValue(undefined),
      ...deps.safetyPush,
    } as TripSafetyPushNotifier;
    const arrivalReassurance = {
      notifyTrustedContactsOnTripCompleted: jest.fn().mockResolvedValue(undefined),
      ...deps.arrivalReassurance,
    } as ArrivalReassuranceSmsService;
    const escalation = {
      notifyTrustedContactsOnAlertSent: jest.fn().mockResolvedValue(undefined),
      ...deps.escalation,
    } as EscalationService;
    const service = new TripsService(
      trips,
      destinations,
      tripEvents,
      new TripStateService(),
      eta,
      safety,
      clock,
      safetyPush,
      arrivalReassurance,
      escalation,
    );
    return {
      service,
      trips,
      destinations,
      tripEvents,
      eta,
      safety,
      safetyPush,
      arrivalReassurance,
      escalation,
      clock,
    };
  }

  it('create renvoie 409 si un trajet est déjà en cours', async () => {
    const { service, trips } = buildService({
      trips: {
        findOngoingByUserId: jest.fn().mockResolvedValue(baseTrip),
      },
    });
    await expect(
      service.create('u1', { destinationId: 'd1', safetyMarginMinutes: 10 } as never),
    ).rejects.toThrow(ConflictException);
    expect(trips.create).not.toHaveBeenCalled();
  });

  it('create enregistre le trajet et un trip_started', async () => {
    const { service, trips, tripEvents } = buildService({});
    const row = await service.create('u1', {
      destinationId: 'd1',
      safetyMarginMinutes: 15,
    } as never);
    expect(row.id).toBe('t1');
    expect(trips.create).toHaveBeenCalled();
    expect(tripEvents.append).toHaveBeenCalledWith(
      't1',
      'trip_started',
      expect.objectContaining({
        userId: 'u1',
        destinationId: 'd1',
        safetyMarginMinutes: 15,
        expectedArrivalAt: '2026-01-01T01:00:00.000Z',
        startedAt: baseTrip.startedAt,
      }),
    );
  });

  it('applyPatch refuse une action invalide', async () => {
    const { service, trips } = buildService({
      trips: {
        findById: jest.fn().mockResolvedValue({ ...baseTrip, status: TripStatus.ACTIVE }),
      },
    });
    await expect(
      service.applyPatch('u1', 't1', { action: TripPatchAction.ENTER_ALERT_SENT }),
    ).rejects.toThrow(BadRequestException);
    expect(trips.updateTrip).not.toHaveBeenCalled();
  });

  it('confirmArrival refuse depuis completed (déjà terminé) via statut non autorisé — completed idempotent', async () => {
    const { service, trips, tripEvents } = buildService({
      trips: {
        findById: jest.fn().mockResolvedValue({ ...baseTrip, status: TripStatus.COMPLETED }),
      },
    });
    const out = await service.confirmArrival('u1', 't1');
    expect(out.status).toBe(TripStatus.COMPLETED);
    expect(trips.updateTrip).not.toHaveBeenCalled();
    expect(tripEvents.append).not.toHaveBeenCalled();
  });

  it('confirmArrival depuis alert_sent écrit user_confirmed_arrival', async () => {
    const updated = { ...baseTrip, status: TripStatus.COMPLETED, closedAt: '2026-01-02T00:00:00.000Z' };
    const { service, trips, tripEvents } = buildService({
      trips: {
        findById: jest
          .fn()
          .mockResolvedValueOnce({ ...baseTrip, status: TripStatus.ALERT_SENT })
          .mockResolvedValue(updated),
        updateTrip: jest.fn().mockResolvedValue(updated),
      },
    });
    const out = await service.confirmArrival('u1', 't1');
    expect(out.status).toBe(TripStatus.COMPLETED);
    expect(trips.updateTrip).toHaveBeenCalledWith('u1', 't1', {
      status: TripStatus.COMPLETED,
      closed_at: expect.any(String),
      safety_escalation_deadline_at: null,
    });
    expect(tripEvents.append).toHaveBeenCalledWith('t1', 'user_confirmed_arrival', {
      from: TripStatus.ALERT_SENT,
      to: TripStatus.COMPLETED,
    });
  });

  it('findOne NotFound', async () => {
    const { service } = buildService({
      trips: { findById: jest.fn().mockResolvedValue(null) },
    });
    await expect(service.findOne('u1', 'x')).rejects.toThrow(NotFoundException);
  });

  it('confirmArrival refuse depuis cancelled', async () => {
    const { service, trips } = buildService({
      trips: {
        findById: jest.fn().mockResolvedValue({ ...baseTrip, status: TripStatus.CANCELLED }),
      },
    });
    await expect(service.confirmArrival('u1', 't1')).rejects.toThrow(BadRequestException);
    expect(trips.updateTrip).not.toHaveBeenCalled();
  });

  it('confirmArrival depuis active fonctionne', async () => {
    const updated = { ...baseTrip, status: TripStatus.COMPLETED, closedAt: '2026-01-02T00:00:00.000Z' };
    const { service, trips, tripEvents } = buildService({
      trips: {
        findById: jest
          .fn()
          .mockResolvedValueOnce({ ...baseTrip, status: TripStatus.ACTIVE })
          .mockResolvedValue(updated),
        updateTrip: jest.fn().mockResolvedValue(updated),
      },
    });
    const out = await service.confirmArrival('u1', 't1');
    expect(out.status).toBe(TripStatus.COMPLETED);
    expect(trips.updateTrip).toHaveBeenCalledWith(
      'u1',
      't1',
      expect.objectContaining({
        status: TripStatus.COMPLETED,
        safety_escalation_deadline_at: null,
      }),
    );
    expect(tripEvents.append).toHaveBeenCalledWith('t1', 'user_confirmed_arrival', {
      from: TripStatus.ACTIVE,
      to: TripStatus.COMPLETED,
    });
  });

  it('applyPatch enter_alert_pending fixe la deadline d’escalade (+2 min)', async () => {
    const updated = {
      ...baseTrip,
      status: TripStatus.ALERT_PENDING,
      safetyEscalationDeadlineAt: '2026-01-01T12:02:00.000Z',
    };
    const { service, trips, safetyPush } = buildService({
      trips: {
        findById: jest.fn().mockResolvedValue({ ...baseTrip, status: TripStatus.ACTIVE }),
        updateTrip: jest.fn().mockResolvedValue(updated),
      },
    });
    await service.applyPatch('u1', 't1', { action: TripPatchAction.ENTER_ALERT_PENDING });
    expect(trips.updateTrip).toHaveBeenCalledWith('u1', 't1', {
      status: TripStatus.ALERT_PENDING,
      safety_escalation_deadline_at: '2026-01-01T12:02:00.000Z',
    });
    expect(safetyPush.notifyCheckInForAlertPending).toHaveBeenCalledWith('u1', 't1');
  });

  it('ackArrival depuis alert_pending → active sans deadline', async () => {
    const updated = {
      ...baseTrip,
      status: TripStatus.ACTIVE,
      safetyEscalationDeadlineAt: undefined,
    };
    const { service, trips, tripEvents } = buildService({
      trips: {
        findById: jest.fn().mockResolvedValue({
          ...baseTrip,
          status: TripStatus.ALERT_PENDING,
          safetyEscalationDeadlineAt: '2026-01-01T12:02:00.000Z',
        }),
        updateTrip: jest.fn().mockResolvedValue(updated),
      },
    });
    const out = await service.ackArrival('u1', 't1', { outcome: AckArrivalOutcome.CONTINUE });
    expect(out.status).toBe(TripStatus.ACTIVE);
    expect(trips.updateTrip).toHaveBeenCalledWith('u1', 't1', {
      status: TripStatus.ACTIVE,
      safety_escalation_deadline_at: null,
    });
    expect(tripEvents.append).toHaveBeenCalledWith('t1', TripEventType.SAFETY_ACK_ARRIVAL, expect.any(Object));
  });
});
