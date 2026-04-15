import type { Trip } from '../mvp/domain/trip.entity';

/** Phrase courte pour SMS d’urgence (coordonnées arrondies uniquement). */
export function describeLastKnownPositionForSms(trip: Trip): string {
  const raw = trip.metadata?.lastKnownPosition as
    | { lat?: unknown; lng?: unknown }
    | undefined;
  const lat = raw?.lat;
  const lng = raw?.lng;
  if (typeof lat === 'number' && typeof lng === 'number' && Number.isFinite(lat) && Number.isFinite(lng)) {
    return ` Dernière position connue (approx.) : ${lat.toFixed(4)}, ${lng.toFixed(4)}.`;
  }
  return '';
}
