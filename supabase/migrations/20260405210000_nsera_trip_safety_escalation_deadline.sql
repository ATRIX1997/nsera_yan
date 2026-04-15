-- Fenêtre 120s en alert_pending avant escalade alert_sent (safety timer serveur).

ALTER TABLE public.trips
  ADD COLUMN IF NOT EXISTS safety_escalation_deadline_at TIMESTAMPTZ;

COMMENT ON COLUMN public.trips.safety_escalation_deadline_at IS
  'Horodatage limite : après passage en alert_pending, sans ack utilisateur, passage automatique en alert_sent (MVP 120s).';
