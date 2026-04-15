/**
 * Statuts trajet (alignés sur l’enum Postgres `nsera_trip_status`).
 */
export enum TripStatus {
  DRAFT = 'draft',
  ACTIVE = 'active',
  COMPLETED = 'completed',
  ALERT_PENDING = 'alert_pending',
  ALERT_SENT = 'alert_sent',
  CANCELLED = 'cancelled',
}
