-- N'Sera — outbound_messages : catégorisation + destinataire (idempotence SMS / webhooks Twilio).

ALTER TABLE public.outbound_messages
  ADD COLUMN IF NOT EXISTS message_kind TEXT,
  ADD COLUMN IF NOT EXISTS recipient_e164 TEXT;

COMMENT ON COLUMN public.outbound_messages.message_kind IS
  'trip_emergency_alert | arrival_reassurance (MVP).';

COMMENT ON COLUMN public.outbound_messages.recipient_e164 IS
  'Destinataire E.164 pour SMS ; idempotence par (trajet, destinataire).';

-- Pas deux envois « actifs » d''urgence vers le même numéro pour un même trajet (les `failed` sont exclus pour permettre un nouvel essai).
CREATE UNIQUE INDEX IF NOT EXISTS ux_outbound_emergency_trip_recipient
  ON public.outbound_messages (trip_id, recipient_e164)
  WHERE message_kind = 'trip_emergency_alert'
    AND status IN ('queued', 'sent', 'delivered');

-- Idem pour la réassurance arrivée.
CREATE UNIQUE INDEX IF NOT EXISTS ux_outbound_reassurance_trip_recipient
  ON public.outbound_messages (trip_id, recipient_e164)
  WHERE message_kind = 'arrival_reassurance'
    AND status IN ('queued', 'sent', 'delivered');
