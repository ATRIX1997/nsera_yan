/** Valeurs `outbound_messages.message_kind` (MVP). */
export const OutboundMessageKind = {
  TRIP_EMERGENCY_ALERT: 'trip_emergency_alert',
  ARRIVAL_REASSURANCE: 'arrival_reassurance',
} as const;

export type OutboundMessageKindValue = (typeof OutboundMessageKind)[keyof typeof OutboundMessageKind];
