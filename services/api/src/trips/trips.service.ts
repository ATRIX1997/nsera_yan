import {
  BadRequestException,
  ConflictException,
  Inject,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import type { Clock } from '../common/clock';
import { CLOCK } from '../common/clock';
import { Trip } from '../mvp/domain/trip.entity';
import { TripStatus } from '../mvp/domain/trip-status.enum';
import type { FavoriteDestinationsRepository } from '../mvp/repositories/favorite-destinations.repository';
import {
  FAVORITE_DESTINATIONS_REPOSITORY,
  TRIP_EVENTS_REPOSITORY,
  TRIPS_REPOSITORY,
} from '../mvp/repositories/repository.tokens';
import type { TripEventsRepository } from '../mvp/repositories/trip-events.repository';
import type { TripsRepository } from '../mvp/repositories/trips.repository';
import { AckArrivalDto, AckArrivalOutcome } from './dto/ack-arrival.dto';
import { ConfirmSafeDto } from './dto/confirm-safe.dto';
import { CreateTripDto } from './dto/create-trip.dto';
import { PatchTripDto } from './dto/patch-trip.dto';
import { TripHeartbeatDto } from './dto/trip-heartbeat.dto';
import { TripEventType } from './trip-event-types';
import { TripPatchAction } from './trip-patch-action.enum';
import { TripStateService } from './trip-state.service';
import { TripsEtaService } from './trips-eta.service';
import { SafetyTimerService } from './safety-timer.service';
import { SAFETY_ESCALATION_WINDOW_MINUTES, addUtcMinutes } from './safety-timer.utils';
import { TripSafetyPushNotifier } from '../notifications/trip-safety-push.notifier';
import { ArrivalReassuranceSmsService } from '../twilio/arrival-reassurance-sms.service';
import { EscalationService } from '../twilio/escalation.service';

@Injectable()
export class TripsService {
  constructor(
    @Inject(TRIPS_REPOSITORY)
    private readonly trips: TripsRepository,
    @Inject(FAVORITE_DESTINATIONS_REPOSITORY)
    private readonly destinations: FavoriteDestinationsRepository,
    @Inject(TRIP_EVENTS_REPOSITORY)
    private readonly tripEvents: TripEventsRepository,
    private readonly tripState: TripStateService,
    private readonly tripsEta: TripsEtaService,
    private readonly safety: SafetyTimerService,
    @Inject(CLOCK)
    private readonly clock: Clock,
    private readonly safetyPush: TripSafetyPushNotifier,
    private readonly arrivalReassurance: ArrivalReassuranceSmsService,
    private readonly escalation: EscalationService,
  ) {}

  async create(userId: string, dto: CreateTripDto): Promise<Trip> {
    const ongoing = await this.trips.findOngoingByUserId(userId);
    if (ongoing) {
      throw new ConflictException(
        'Un trajet est déjà en cours pour cet utilisateur (active, alert_pending ou alert_sent).',
      );
    }
    const dest = await this.destinations.findById(userId, dto.destinationId);
    if (!dest) {
      throw new BadRequestException('destination_id inconnu pour cet utilisateur');
    }
    const startedAt = new Date();
    const expectedArrivalAt = await this.tripsEta.computeExpectedArrivalAtIso({
      startedAt,
      destination: dest,
      dto,
    });
    const trip = await this.trips.create(
      userId,
      {
        destinationId: dto.destinationId,
        safetyMarginMinutes: dto.safetyMarginMinutes,
        expectedArrivalAt,
      },
      TripStatus.ACTIVE,
    );
    await this.tripEvents.append(trip.id, TripEventType.TRIP_STARTED, {
      userId,
      destinationId: dto.destinationId,
      safetyMarginMinutes: dto.safetyMarginMinutes,
      expectedArrivalAt,
      startedAt: trip.startedAt,
    });
    return trip;
  }

  async findActive(userId: string): Promise<{ trip: Trip | null }> {
    const trip = await this.trips.findOngoingByUserId(userId);
    return { trip };
  }

  async findHistoryPage(
    userId: string,
    params: { limit: number; offset: number },
  ): Promise<{ items: Trip[]; total: number; limit: number; offset: number }> {
    const { items, total } = await this.trips.findHistoryPage(userId, params);
    return { items, total, limit: params.limit, offset: params.offset };
  }

  async findOne(userId: string, id: string): Promise<Trip> {
    const row = await this.trips.findById(userId, id);
    if (!row) {
      throw new NotFoundException('Trajet introuvable');
    }
    return row;
  }

  async heartbeat(userId: string, id: string, dto: TripHeartbeatDto): Promise<Trip> {
    const trip = await this.trips.findById(userId, id);
    if (!trip) {
      throw new NotFoundException('Trajet introuvable');
    }
    if (!this.tripState.isOngoing(trip.status)) {
      throw new BadRequestException('heartbeat réservé à un trajet en cours');
    }
    let latest = await this.safety.refreshTripSafetyState(userId, id);
    if (!latest) {
      throw new NotFoundException('Trajet introuvable');
    }
    if (dto.lat != null && dto.lng != null) {
      const merged = {
        ...latest.metadata,
        lastKnownPosition: {
          lat: dto.lat,
          lng: dto.lng,
          at: this.clock.now().toISOString(),
        },
      };
      const withPos = await this.trips.updateTrip(userId, id, { metadata: merged });
      if (withPos) {
        latest = withPos;
      }
    }
    return latest;
  }

  /**
   * Règle MVP documentée (README) :
   * - `alert_pending` / `alert_sent` + outcome `continue` → `active`, deadline effacée.
   * - `alert_*` + `arrived` → même effet que `POST …/complete`.
   * - `active` en retard (ETA+marge dépassée) → décale `expected_arrival_at` (défaut +15 min) pour éviter une alerte immédiate.
   */
  async ackArrival(userId: string, id: string, dto: AckArrivalDto): Promise<Trip> {
    const trip = await this.trips.findById(userId, id);
    if (!trip) {
      throw new NotFoundException('Trajet introuvable');
    }
    const outcome = dto.outcome ?? AckArrivalOutcome.CONTINUE;
    const now = this.clock.now();

    if (trip.status === TripStatus.ACTIVE) {
      if (!this.safety.isPastEtaDeadline(trip, now)) {
        throw new BadRequestException(
          'ack-arrival: trajet actif non en retard — utiliser POST /trips/:id/confirm-safe pour une confirmation proactive',
        );
      }
      const extend = dto.extendEtaMinutes ?? 15;
      const newEta = addUtcMinutes(now, extend).toISOString();
      const updated = await this.trips.updateTrip(userId, id, {
        expected_arrival_at: newEta,
      });
      if (!updated) {
        throw new NotFoundException('Trajet introuvable');
      }
      await this.tripEvents.append(id, TripEventType.SAFETY_ACK_ARRIVAL, {
        from: TripStatus.ACTIVE,
        scenario: 'active_late_eta_shift',
        extendEtaMinutes: extend,
        newExpectedArrivalAt: newEta,
      });
      return updated;
    }

    if (trip.status === TripStatus.ALERT_PENDING || trip.status === TripStatus.ALERT_SENT) {
      if (outcome === AckArrivalOutcome.ARRIVED) {
        return this.confirmArrival(userId, id);
      }
      const updated = await this.trips.updateTrip(userId, id, {
        status: TripStatus.ACTIVE,
        safety_escalation_deadline_at: null,
      });
      if (!updated) {
        throw new NotFoundException('Trajet introuvable');
      }
      await this.tripEvents.append(id, TripEventType.SAFETY_ACK_ARRIVAL, {
        from: trip.status,
        to: TripStatus.ACTIVE,
        scenario: 'exit_alert_continue_trip',
      });
      return updated;
    }

    throw new BadRequestException(
      `ack-arrival impossible depuis le statut "${trip.status}"`,
    );
  }

  async confirmSafe(userId: string, id: string, dto: ConfirmSafeDto): Promise<Trip> {
    const trip = await this.trips.findById(userId, id);
    if (!trip) {
      throw new NotFoundException('Trajet introuvable');
    }
    if (trip.status !== TripStatus.ACTIVE) {
      throw new BadRequestException('confirm-safe réservé au statut active');
    }
    await this.tripEvents.append(id, TripEventType.PROACTIVE_SAFE_CONFIRM, {
      at: this.clock.now().toISOString(),
      note: dto.note ?? null,
    });
    return trip;
  }

  async applyPatch(userId: string, id: string, dto: PatchTripDto): Promise<Trip> {
    const current = await this.trips.findById(userId, id);
    if (!current) {
      throw new NotFoundException('Trajet introuvable');
    }
    const next = this.tripState.resolvePatchAction(current.status, dto.action);
    if (next === null) {
      throw new BadRequestException(
        `Action "${dto.action}" interdite depuis le statut "${current.status}"`,
      );
    }
    const nowIso = this.clock.now().toISOString();
    let safetyDeadline: string | null | undefined;
    if (next === TripStatus.ALERT_PENDING) {
      safetyDeadline = addUtcMinutes(
        this.clock.now(),
        SAFETY_ESCALATION_WINDOW_MINUTES,
      ).toISOString();
    } else if (next === TripStatus.ALERT_SENT || next === TripStatus.CANCELLED) {
      safetyDeadline = null;
    }
    const patch =
      next === TripStatus.CANCELLED
        ? {
            status: next,
            closed_at: nowIso,
            safety_escalation_deadline_at: null as string | null,
          }
        : {
            status: next,
            ...(safetyDeadline !== undefined
              ? { safety_escalation_deadline_at: safetyDeadline }
              : {}),
          };
    const updated = await this.trips.updateTrip(userId, id, patch);
    if (!updated) {
      throw new NotFoundException('Trajet introuvable');
    }
    const eventType = this.eventTypeForPatch(dto.action);
    await this.tripEvents.append(id, eventType, {
      from: current.status,
      to: next,
      action: dto.action,
    });
    if (next === TripStatus.ALERT_PENDING) {
      await this.safetyPush.notifyCheckInForAlertPending(userId, id);
    }
    if (next === TripStatus.ALERT_SENT) {
      void this.escalation.notifyTrustedContactsOnAlertSent(id);
    }
    return updated;
  }

  /** Confirmation d’arrivée par l’utilisateur : `completed` + événement dédié. */
  async confirmArrival(userId: string, id: string): Promise<Trip> {
    const current = await this.trips.findById(userId, id);
    if (!current) {
      throw new NotFoundException('Trajet introuvable');
    }
    if (current.status === TripStatus.COMPLETED) {
      return current;
    }
    if (!this.tripState.canUserConfirmArrival(current.status)) {
      throw new BadRequestException(
        `Impossible de confirmer l’arrivée depuis le statut "${current.status}"`,
      );
    }
    const updated = await this.trips.updateTrip(userId, id, {
      status: TripStatus.COMPLETED,
      closed_at: new Date().toISOString(),
      safety_escalation_deadline_at: null,
    });
    if (!updated) {
      throw new NotFoundException('Trajet introuvable');
    }
    await this.tripEvents.append(id, TripEventType.USER_CONFIRMED_ARRIVAL, {
      from: current.status,
      to: TripStatus.COMPLETED,
    });
    void this.arrivalReassurance.notifyTrustedContactsOnTripCompleted(id);
    return updated;
  }

  private eventTypeForPatch(action: TripPatchAction): string {
    switch (action) {
      case TripPatchAction.CANCEL:
        return TripEventType.TRIP_CANCELLED;
      case TripPatchAction.ENTER_ALERT_PENDING:
        return TripEventType.ALERT_PENDING_ENTERED;
      case TripPatchAction.ENTER_ALERT_SENT:
        return TripEventType.ALERT_SENT_ENTERED;
      default:
        return TripEventType.TRIP_CANCELLED;
    }
  }
}
