import { Trip } from '../domain/trip.entity';
import { TripStatus } from '../domain/trip-status.enum';

export type TripRow = {
  id: string;
  user_id: string;
  destination_id: string;
  safety_margin_minutes: number;
  status: TripStatus;
  started_at: string;
  expected_arrival_at: string | null;
  closed_at: string | null;
  safety_escalation_deadline_at?: string | null;
  metadata: Record<string, unknown>;
};

export function mapTripRow(r: TripRow): Trip {
  return {
    id: r.id,
    userId: r.user_id,
    destinationId: r.destination_id,
    safetyMarginMinutes: r.safety_margin_minutes,
    status: r.status,
    startedAt: r.started_at,
    expectedArrivalAt: r.expected_arrival_at ?? undefined,
    closedAt: r.closed_at ?? undefined,
    safetyEscalationDeadlineAt: r.safety_escalation_deadline_at ?? undefined,
    metadata: r.metadata ?? {},
  };
}
