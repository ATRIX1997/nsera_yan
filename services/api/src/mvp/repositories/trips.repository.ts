import { Trip } from '../domain/trip.entity';
import { TripStatus } from '../domain/trip-status.enum';
import type { TripRowPatch } from './trip-patch.types';

export interface CreateTripInput {
  destinationId: string;
  safetyMarginMinutes: number;
  /** ISO 8601 — calculée à la création (ETA voyage). */
  expectedArrivalAt: string;
}

export interface TripsRepository {
  create(userId: string, input: CreateTripInput, initialStatus: TripStatus): Promise<Trip>;
  /** Au plus un trajet « en cours » (active, alert_pending, alert_sent). */
  findOngoingByUserId(userId: string): Promise<Trip | null>;
  findHistoryPage(
    userId: string,
    params: { limit: number; offset: number },
  ): Promise<{ items: Trip[]; total: number }>;
  findById(userId: string, id: string): Promise<Trip | null>;
  /** Service role uniquement (cron, SMS) — pas de filtre user. */
  findByTripIdInternal(tripId: string): Promise<Trip | null>;
  updateTrip(userId: string, id: string, patch: TripRowPatch): Promise<Trip | null>;

  /**
   * Mise à jour seulement si le statut courant correspond (idempotence cron / heartbeats).
   */
  updateTripIfStatus(
    userId: string,
    id: string,
    ifStatus: TripStatus,
    patch: TripRowPatch,
  ): Promise<Trip | null>;

  /** Scan interne (cron / service_role) : trajets `active` avec ETA renseignée. */
  findAllActiveTripsWithEta(): Promise<Trip[]>;

  /** Scan interne : `alert_pending` dont la deadline d’escalade est dépassée. */
  findAlertPendingPastEscalationDeadline(deadlineBeforeOrEqualIso: string): Promise<Trip[]>;
}
