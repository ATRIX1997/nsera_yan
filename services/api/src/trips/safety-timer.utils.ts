import type { Trip } from '../mvp/domain/trip.entity';

/** Durée entre `alert_pending` et passage automatique en `alert_sent` (MVP). */
export const SAFETY_ESCALATION_WINDOW_MINUTES = 2;

/** Instant limite : `expected_arrival_at` + `safety_margin_minutes` (UTC). */
export function tripEtaWithMarginEndsAt(trip: Pick<Trip, 'expectedArrivalAt' | 'safetyMarginMinutes'>): Date | null {
  if (!trip.expectedArrivalAt) {
    return null;
  }
  const base = new Date(trip.expectedArrivalAt);
  if (Number.isNaN(base.getTime())) {
    return null;
  }
  const d = new Date(base);
  d.setUTCMinutes(d.getUTCMinutes() + trip.safetyMarginMinutes);
  return d;
}

export function addUtcMinutes(from: Date, minutes: number): Date {
  const d = new Date(from);
  d.setUTCMinutes(d.getUTCMinutes() + minutes);
  return d;
}
