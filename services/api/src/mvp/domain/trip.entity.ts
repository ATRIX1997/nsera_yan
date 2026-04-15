import { TripStatus } from './trip-status.enum';

export interface Trip {
  id: string;
  userId: string;
  destinationId: string;
  safetyMarginMinutes: number;
  status: TripStatus;
  startedAt: string;
  expectedArrivalAt?: string;
  closedAt?: string;
  /** Fin de la fenêtre 120s après entrée en `alert_pending` (escalade vers `alert_sent`). */
  safetyEscalationDeadlineAt?: string | null;
  metadata: Record<string, unknown>;
}
