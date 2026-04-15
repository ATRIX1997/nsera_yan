/** Types d’événements persistés dans `trip_events.type`. */
export const TripEventType = {
  TRIP_STARTED: 'trip_started',
  TRIP_CANCELLED: 'trip_cancelled',
  ALERT_PENDING_ENTERED: 'alert_pending_entered',
  ALERT_SENT_ENTERED: 'alert_sent_entered',
  USER_CONFIRMED_ARRIVAL: 'user_confirmed_arrival',
  /** ETA + marge dépassées → entrée en `alert_pending` (timer serveur ou heartbeat). */
  ETA_MISSED: 'eta_missed',
  /** Fin des 120s en `alert_pending` sans ack → `alert_sent` + file sortante. */
  ESCALATION_ALERT_SENT: 'escalation_alert_sent',
  /** Utilisateur confirme qu’il va bien (fenêtre d’alerte ou retard avant alerte). */
  SAFETY_ACK_ARRIVAL: 'safety_ack_arrival',
  /** Confirmation proactive sur trajet `active` (sans alerte). */
  PROACTIVE_SAFE_CONFIRM: 'proactive_safe_confirm',
} as const;
