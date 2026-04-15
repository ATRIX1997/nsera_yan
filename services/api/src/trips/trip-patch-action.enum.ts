/**
 * Actions autorisées sur `PATCH /trips/:id` (machine à états explicite).
 * La clôture « arrivée confirmée » est réservée à `POST /trips/:id/complete`.
 */
export enum TripPatchAction {
  CANCEL = 'cancel',
  ENTER_ALERT_PENDING = 'enter_alert_pending',
  ENTER_ALERT_SENT = 'enter_alert_sent',
}
