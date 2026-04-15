-- N'Sera — schéma core : PostGIS, métier DSTF, RLS par utilisateur (auth.uid()).
-- Dépendances : Supabase Auth (auth.users). PostGIS activé sur le projet.

-- ---------------------------------------------------------------------------
-- Extensions
-- ---------------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS postgis;

-- ---------------------------------------------------------------------------
-- Profil applicatif (1:1 avec auth.users)
-- ---------------------------------------------------------------------------
CREATE TABLE public.users (
  id UUID PRIMARY KEY REFERENCES auth.users (id) ON DELETE CASCADE,
  display_name TEXT,
  locale TEXT DEFAULT 'fr',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE public.users IS
  'Profil N''Sera ; id = sub JWT Supabase (auth.users).';

-- ---------------------------------------------------------------------------
-- Destinations favorites (point géographique WGS84)
-- ---------------------------------------------------------------------------
CREATE TABLE public.destinations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid (),
  user_id UUID NOT NULL REFERENCES public.users (id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  -- Point lon/lat, SRID 4326 (WGS84). Insérer avec :
  -- ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography
  coords GEOGRAPHY (Point, 4326) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_destinations_user_id ON public.destinations (user_id);
CREATE INDEX idx_destinations_coords_gist ON public.destinations USING GIST (coords);

COMMENT ON TABLE public.destinations IS
  'Favoris géolocalisés ; recherche par proximité via idx GIST sur coords.';

-- ---------------------------------------------------------------------------
-- Contacts de confiance
-- ---------------------------------------------------------------------------
CREATE TABLE public.trusted_contacts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid (),
  user_id UUID NOT NULL REFERENCES public.users (id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  channel TEXT NOT NULL CHECK (
    channel IN ('SMS', 'WHATSAPP', 'CALL')
  ),
  -- E.164 recommandé pour Twilio / WhatsApp
  phone_e164 TEXT NOT NULL,
  metadata JSONB NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_trusted_contacts_user_id ON public.trusted_contacts (user_id);

-- ---------------------------------------------------------------------------
-- Trajets
-- ---------------------------------------------------------------------------
CREATE TABLE public.trips (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid (),
  user_id UUID NOT NULL REFERENCES public.users (id) ON DELETE CASCADE,
  destination_id UUID NOT NULL REFERENCES public.destinations (id) ON DELETE RESTRICT,
  margin_minutes INTEGER NOT NULL CHECK (
    margin_minutes >= 0
    AND margin_minutes <= 24 * 60
  ),
  status TEXT NOT NULL DEFAULT 'ACTIVE' CHECK (
    status IN (
      'ACTIVE',
      'COMPLETED',
      'ALERT_PENDING',
      'ALERT_SENT'
    )
  ),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_trips_user_id ON public.trips (user_id);
CREATE INDEX idx_trips_destination_id ON public.trips (destination_id);
CREATE INDEX idx_trips_user_created ON public.trips (user_id, created_at DESC);
CREATE INDEX idx_trips_user_status ON public.trips (user_id, status)
WHERE
  status <> 'COMPLETED';

-- ---------------------------------------------------------------------------
-- Journal d’événements trajet (géofence, timers, transitions — audit / replay)
-- ---------------------------------------------------------------------------
CREATE TABLE public.trip_events (
  id BIGSERIAL PRIMARY KEY,
  trip_id UUID NOT NULL REFERENCES public.trips (id) ON DELETE CASCADE,
  event_type TEXT NOT NULL,
  -- ex. { "from": "ACTIVE", "to": "ALERT_PENDING" }, coords issues du mobile, etc.
  payload JSONB NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_trip_events_trip_id ON public.trip_events (trip_id, created_at DESC);

COMMENT ON TABLE public.trip_events IS
  'Événements append-only ; RLS via jointure sur trips.user_id.';

-- ---------------------------------------------------------------------------
-- Jetons FCM / push par appareil
-- ---------------------------------------------------------------------------
CREATE TABLE public.device_tokens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid (),
  user_id UUID NOT NULL REFERENCES public.users (id) ON DELETE CASCADE,
  token TEXT NOT NULL,
  platform TEXT CHECK (
    platform IS NULL
    OR platform IN ('android', 'ios', 'web')
  ),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (user_id, token)
);

CREATE INDEX idx_device_tokens_user_id ON public.device_tokens (user_id);

-- ---------------------------------------------------------------------------
-- Logs livraison messages (Twilio / WhatsApp webhooks — futur)
-- ---------------------------------------------------------------------------
CREATE TABLE public.message_delivery_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid (),
  user_id UUID NOT NULL REFERENCES public.users (id) ON DELETE CASCADE,
  trip_id UUID REFERENCES public.trips (id) ON DELETE SET NULL,
  trusted_contact_id UUID REFERENCES public.trusted_contacts (id) ON DELETE SET NULL,
  provider TEXT NOT NULL CHECK (
    provider IN ('twilio', 'whatsapp', 'other')
  ),
  channel TEXT,
  to_e164 TEXT,
  status TEXT NOT NULL CHECK (
    status IN (
      'queued',
      'sent',
      'delivered',
      'failed',
      'read'
    )
  ),
  external_message_id TEXT,
  error_code TEXT,
  raw_webhook JSONB,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_message_delivery_logs_user_created ON public.message_delivery_logs (
  user_id,
  created_at DESC
);

CREATE INDEX idx_message_delivery_logs_trip ON public.message_delivery_logs (trip_id)
WHERE
  trip_id IS NOT NULL;

COMMENT ON TABLE public.message_delivery_logs IS
  'Traçabilité envois / webhooks ; ne pas y stocker de secrets en clair.';

-- ---------------------------------------------------------------------------
-- Triggers updated_at
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.nsera_set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END;
$$;

CREATE TRIGGER tr_users_updated_at
BEFORE UPDATE ON public.users
FOR EACH ROW
EXECUTE PROCEDURE public.nsera_set_updated_at ();

CREATE TRIGGER tr_destinations_updated_at
BEFORE UPDATE ON public.destinations
FOR EACH ROW
EXECUTE PROCEDURE public.nsera_set_updated_at ();

CREATE TRIGGER tr_trusted_contacts_updated_at
BEFORE UPDATE ON public.trusted_contacts
FOR EACH ROW
EXECUTE PROCEDURE public.nsera_set_updated_at ();

CREATE TRIGGER tr_trips_updated_at
BEFORE UPDATE ON public.trips
FOR EACH ROW
EXECUTE PROCEDURE public.nsera_set_updated_at ();

CREATE TRIGGER tr_device_tokens_updated_at
BEFORE UPDATE ON public.device_tokens
FOR EACH ROW
EXECUTE PROCEDURE public.nsera_set_updated_at ();

-- ---------------------------------------------------------------------------
-- Création automatique de public.users à l’inscription Auth
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.nsera_handle_new_auth_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.users (id)
    VALUES (NEW.id)
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW
EXECUTE PROCEDURE public.nsera_handle_new_auth_user ();

-- ---------------------------------------------------------------------------
-- RLS
-- ---------------------------------------------------------------------------
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.destinations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.trusted_contacts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.trips ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.trip_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.device_tokens ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.message_delivery_logs ENABLE ROW LEVEL SECURITY;

-- users : sa propre ligne uniquement
CREATE POLICY users_select_own ON public.users FOR SELECT
  USING (id = (SELECT auth.uid()));

CREATE POLICY users_update_own ON public.users FOR UPDATE
  USING (id = (SELECT auth.uid()))
  WITH CHECK (id = (SELECT auth.uid()));

CREATE POLICY users_insert_own ON public.users FOR INSERT
  WITH CHECK (id = (SELECT auth.uid()));

-- destinations
CREATE POLICY destinations_all_own ON public.destinations FOR ALL
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (user_id = (SELECT auth.uid()));

-- trusted_contacts
CREATE POLICY trusted_contacts_all_own ON public.trusted_contacts FOR ALL
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (user_id = (SELECT auth.uid()));

-- trips : destination doit appartenir au même utilisateur (anti-UUID deviné)
CREATE POLICY trips_select_own ON public.trips FOR SELECT
  USING (user_id = (SELECT auth.uid()));

CREATE POLICY trips_insert_own ON public.trips FOR INSERT
  WITH CHECK (
    user_id = (SELECT auth.uid())
    AND EXISTS (
      SELECT 1
      FROM public.destinations d
      WHERE
        d.id = destination_id
        AND d.user_id = (SELECT auth.uid())
    )
  );

CREATE POLICY trips_update_own ON public.trips FOR UPDATE
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (
    user_id = (SELECT auth.uid())
    AND EXISTS (
      SELECT 1
      FROM public.destinations d
      WHERE
        d.id = destination_id
        AND d.user_id = (SELECT auth.uid())
    )
  );

CREATE POLICY trips_delete_own ON public.trips FOR DELETE
  USING (user_id = (SELECT auth.uid()));

-- trip_events : via trajet appartenant à l’utilisateur
CREATE POLICY trip_events_select_own ON public.trip_events FOR SELECT
  USING (
    EXISTS (
      SELECT 1
      FROM public.trips t
      WHERE
        t.id = trip_events.trip_id
        AND t.user_id = (SELECT auth.uid())
    )
  );

CREATE POLICY trip_events_insert_own ON public.trip_events FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.trips t
      WHERE
        t.id = trip_events.trip_id
        AND t.user_id = (SELECT auth.uid())
    )
  );

-- Pas d’UPDATE/DELETE sur trip_events (journal append-only) — pas de politique

-- device_tokens
CREATE POLICY device_tokens_all_own ON public.device_tokens FOR ALL
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (user_id = (SELECT auth.uid()));

-- message_delivery_logs : FKs optionnelles doivent rester dans le périmètre utilisateur
CREATE POLICY message_delivery_logs_select_own ON public.message_delivery_logs FOR SELECT
  USING (user_id = (SELECT auth.uid()));

CREATE POLICY message_delivery_logs_insert_own ON public.message_delivery_logs FOR INSERT
  WITH CHECK (
    user_id = (SELECT auth.uid())
    AND (
      trip_id IS NULL
      OR EXISTS (
        SELECT 1
        FROM public.trips t
        WHERE
          t.id = trip_id
          AND t.user_id = (SELECT auth.uid())
      )
    )
    AND (
      trusted_contact_id IS NULL
      OR EXISTS (
        SELECT 1
        FROM public.trusted_contacts c
        WHERE
          c.id = trusted_contact_id
          AND c.user_id = (SELECT auth.uid())
      )
    )
  );

CREATE POLICY message_delivery_logs_update_own ON public.message_delivery_logs FOR UPDATE
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (
    user_id = (SELECT auth.uid())
    AND (
      trip_id IS NULL
      OR EXISTS (
        SELECT 1
        FROM public.trips t
        WHERE
          t.id = trip_id
          AND t.user_id = (SELECT auth.uid())
      )
    )
    AND (
      trusted_contact_id IS NULL
      OR EXISTS (
        SELECT 1
        FROM public.trusted_contacts c
        WHERE
          c.id = trusted_contact_id
          AND c.user_id = (SELECT auth.uid())
      )
    )
  );

CREATE POLICY message_delivery_logs_delete_own ON public.message_delivery_logs FOR DELETE
  USING (user_id = (SELECT auth.uid()));

-- ---------------------------------------------------------------------------
-- Vue utilitaire : destinations avec lat/lng (évite ST_X/ST_Y côté appli)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW public.v_destinations_latlng
WITH
  (security_invoker = TRUE) AS
SELECT
  id,
  user_id,
  name,
  ST_X (coords::geometry) AS lng,
  ST_Y (coords::geometry) AS lat,
  created_at,
  updated_at
FROM
  public.destinations;

COMMENT ON VIEW public.v_destinations_latlng IS
  'Lecture seule ; pour INSERT/UPDATE utiliser la table destinations + geography.';

-- La vue hérite souvent des politiques de la table sous-jacente en PG15+ ;
-- sous Supabase, préférer SELECT sur la table + expressions PostGIS si besoin de verrouiller.

GRANT SELECT ON public.v_destinations_latlng TO authenticated;

-- ---------------------------------------------------------------------------
-- Grants (rôle client Supabase)
-- ---------------------------------------------------------------------------
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.users TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.destinations TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.trusted_contacts TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.trips TO authenticated;
GRANT SELECT, INSERT ON public.trip_events TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.device_tokens TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.message_delivery_logs TO authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.trip_events_id_seq TO authenticated;
