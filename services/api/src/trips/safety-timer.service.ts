import { Inject, Injectable } from '@nestjs/common';
import type { Trip } from '../mvp/domain/trip.entity';
import { TripStatus } from '../mvp/domain/trip-status.enum';
import {
  TRIP_EVENTS_REPOSITORY,
  TRIPS_REPOSITORY,
} from '../mvp/repositories/repository.tokens';
import type { TripEventsRepository } from '../mvp/repositories/trip-events.repository';
import type { TripsRepository } from '../mvp/repositories/trips.repository';
import type { Clock } from '../common/clock';
import { CLOCK } from '../common/clock';
import { TripEventType } from './trip-event-types';
import {
  SAFETY_ESCALATION_WINDOW_MINUTES,
  addUtcMinutes,
  tripEtaWithMarginEndsAt,
} from './safety-timer.utils';
import { TripSafetyPushNotifier } from '../notifications/trip-safety-push.notifier';
import { EscalationService } from '../twilio/escalation.service';

/**
 * Détection dépassement ETA+marge → `alert_pending` ; fenêtre 120s → `alert_sent` + file sortante.
 * Appelé par le cron et par `POST /trips/:id/heartbeat`.
 */
@Injectable()
export class SafetyTimerService {
  constructor(
    @Inject(TRIPS_REPOSITORY)
    private readonly trips: TripsRepository,
    @Inject(TRIP_EVENTS_REPOSITORY)
    private readonly tripEvents: TripEventsRepository,
    @Inject(CLOCK)
    private readonly clock: Clock,
    private readonly escalation: EscalationService,
    private readonly safetyPush: TripSafetyPushNotifier,
  ) {}

  /** Utilisé par l’API ack-arrival (trajet `active` en retard, avant bascule auto). */
  isPastEtaDeadline(trip: Trip, at: Date): boolean {
    const end = tripEtaWithMarginEndsAt(trip);
    if (!end) {
      return false;
    }
    return at > end;
  }

  async processDueSafetyTransitions(): Promise<void> {
    await this.processEtaMisses();
    await this.processEscalations();
  }

  async processEtaMisses(): Promise<void> {
    const now = this.clock.now();
    const candidates = await this.trips.findAllActiveTripsWithEta();
    for (const trip of candidates) {
      await this.tryPromoteActiveToAlertPending(trip, now);
    }
  }

  async processEscalations(): Promise<void> {
    const nowIso = this.clock.now().toISOString();
    const candidates = await this.trips.findAlertPendingPastEscalationDeadline(nowIso);
    for (const trip of candidates) {
      await this.tryEscalateAlertPending(trip, this.clock.now());
    }
  }

  /**
   * Réévalue un trajet après heartbeat (ETA manquée et/ou escalade).
   */
  async refreshTripSafetyState(userId: string, tripId: string): Promise<Trip | null> {
    let row = await this.trips.findById(userId, tripId);
    if (!row) {
      return null;
    }
    const now = this.clock.now();
    const afterEsc = await this.tryEscalateAlertPending(row, now);
    if (afterEsc) {
      row = afterEsc;
    }
    const afterEta = await this.tryPromoteActiveToAlertPending(row, now);
    if (afterEta) {
      row = afterEta;
    }
    return this.trips.findById(userId, tripId);
  }

  private async tryPromoteActiveToAlertPending(trip: Trip, now: Date): Promise<Trip | null> {
    if (trip.status !== TripStatus.ACTIVE) {
      return null;
    }
    const end = tripEtaWithMarginEndsAt(trip);
    if (!end || now <= end) {
      return null;
    }
    const deadline = addUtcMinutes(now, SAFETY_ESCALATION_WINDOW_MINUTES).toISOString();
    const updated = await this.trips.updateTripIfStatus(trip.userId, trip.id, TripStatus.ACTIVE, {
      status: TripStatus.ALERT_PENDING,
      safety_escalation_deadline_at: deadline,
    });
    if (!updated) {
      return null;
    }
    await this.tripEvents.append(trip.id, TripEventType.ETA_MISSED, {
      from: TripStatus.ACTIVE,
      to: TripStatus.ALERT_PENDING,
      expectedArrivalAt: trip.expectedArrivalAt,
      safetyMarginMinutes: trip.safetyMarginMinutes,
      safetyEscalationDeadlineAt: deadline,
      detectedAt: now.toISOString(),
    });
    await this.safetyPush.notifyCheckInForAlertPending(trip.userId, trip.id);
    return updated;
  }

  private async tryEscalateAlertPending(trip: Trip, now: Date): Promise<Trip | null> {
    if (trip.status !== TripStatus.ALERT_PENDING) {
      return null;
    }
    if (!trip.safetyEscalationDeadlineAt) {
      return null;
    }
    if (now < new Date(trip.safetyEscalationDeadlineAt)) {
      return null;
    }
    const updated = await this.trips.updateTripIfStatus(
      trip.userId,
      trip.id,
      TripStatus.ALERT_PENDING,
      {
        status: TripStatus.ALERT_SENT,
        safety_escalation_deadline_at: null,
      },
    );
    if (!updated) {
      return null;
    }
    await this.tripEvents.append(trip.id, TripEventType.ESCALATION_ALERT_SENT, {
      from: TripStatus.ALERT_PENDING,
      to: TripStatus.ALERT_SENT,
      deadlineAt: trip.safetyEscalationDeadlineAt,
      escalatedAt: now.toISOString(),
    });
    await this.escalation.notifyTrustedContactsOnAlertSent(trip.id);
    return updated;
  }
}
