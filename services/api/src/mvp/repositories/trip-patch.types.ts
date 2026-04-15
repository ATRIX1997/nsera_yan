import { TripStatus } from '../domain/trip-status.enum';

/** Mise à jour partielle trajet (API + safety timer interne). */
export type TripRowPatch = {
  status?: TripStatus;
  closed_at?: string | null;
  safety_escalation_deadline_at?: string | null;
  expected_arrival_at?: string | null;
  /** Remplace le JSON `metadata` (fusion côté appelant si besoin). */
  metadata?: Record<string, unknown>;
};
