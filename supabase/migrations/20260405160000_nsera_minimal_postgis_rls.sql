-- N'Sera — schéma minimal PostGIS + RLS (profiles, destinations, trajets, audit, devices, outbound).
-- Remplace les tables `public.users` / RPC legacy des migrations 20250405* si elles ont été appliquées.

-- ---------------------------------------------------------------------------
-- Nettoyage schéma précédent (20250405120000, 20250405123000)
-- ---------------------------------------------------------------------------
DROP VIEW IF EXISTS public.v_destinations_latlng;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

DROP FUNCTION IF EXISTS public.nsera_handle_new_auth_user () CASCADE;

DROP FUNCTION IF EXISTS public.nsera_set_updated_at () CASCADE;

DROP FUNCTION IF EXISTS public.nsera_dest_insert (uuid, text, double precision, double precision) CASCADE;

DROP FUNCTION IF EXISTS public.nsera_dest_update (uuid, uuid, text, double precision, double precision) CASCADE;

DROP TABLE IF EXISTS public.trip_events CASCADE;

DROP TABLE IF EXISTS public.message_delivery_logs CASCADE;

DROP TABLE IF EXISTS public.trips CASCADE;

DROP TABLE IF EXISTS public.trusted_contacts CASCADE;

DROP TABLE IF EXISTS public.destinations CASCADE;

DROP TABLE IF EXISTS public.device_tokens CASCADE;

DROP TABLE IF EXISTS public.users CASCADE;

-- ---------------------------------------------------------------------------
-- Extensions
-- ---------------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS postgis;

-- ---------------------------------------------------------------------------
-- Types énumérés
-- ---------------------------------------------------------------------------
CREATE TYPE public.nsera_preferred_channel AS ENUM (
  'sms',
  'whatsapp',
  'call'
);

CREATE TYPE public.nsera_trip_status AS ENUM (
  'draft',
  'active',
  'completed',
  'alert_pending',
  'alert_sent',
  'cancelled'
);

CREATE TYPE public.nsera_outbound_message_status AS ENUM (
  'queued',
  'sent',
  'delivered',
  'failed'
);

-- ---------------------------------------------------------------------------
-- profiles : id = sub JWT (auth.users)
-- ---------------------------------------------------------------------------
CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users (id) ON DELETE CASCADE,
  display_name TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE public.profiles IS
  'Profil N''Sera ; PK = auth.users.id (JWT sub).';

CREATE INDEX idx_profiles_created_at ON public.profiles (created_at DESC);

-- ---------------------------------------------------------------------------
-- destinations
-- ---------------------------------------------------------------------------
CREATE TABLE public.destinations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid (),
  user_id UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  geom GEOGRAPHY (Point, 4326) NOT NULL,
  address_text TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_destinations_user_id ON public.destinations (user_id);

CREATE INDEX idx_destinations_geom_gist ON public.destinations USING GIST (geom);

COMMENT ON COLUMN public.destinations.geom IS
  'WGS84 ; insérer avec ST_SetSRID(ST_MakePoint(lon, lat), 4326)::geography';

-- ---------------------------------------------------------------------------
-- trusted_contacts
-- ---------------------------------------------------------------------------
CREATE TABLE public.trusted_contacts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid (),
  user_id UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  display_name TEXT NOT NULL,
  phone_e164 TEXT NOT NULL,
  preferred_channel public.nsera_preferred_channel NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_trusted_contacts_user_id ON public.trusted_contacts (user_id);

-- ---------------------------------------------------------------------------
-- trips
-- ---------------------------------------------------------------------------
CREATE TABLE public.trips (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid (),
  user_id UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  destination_id UUID NOT NULL REFERENCES public.destinations (id) ON DELETE RESTRICT,
  status public.nsera_trip_status NOT NULL DEFAULT 'draft',
  safety_margin_minutes INTEGER NOT NULL CHECK (
    safety_margin_minutes >= 0
    AND safety_margin_minutes <= 24 * 60
  ),
  started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  expected_arrival_at TIMESTAMPTZ,
  closed_at TIMESTAMPTZ,
  last_known_geom GEOGRAPHY (Point, 4326),
  metadata JSONB NOT NULL DEFAULT '{}'
);

CREATE INDEX idx_trips_user_id ON public.trips (user_id);

CREATE INDEX idx_trips_destination_id ON public.trips (destination_id);

CREATE INDEX idx_trips_user_status ON public.trips (user_id, status);

COMMENT ON COLUMN public.trips.last_known_geom IS
  'Dernière position connue (WGS84), nullable.';

-- ---------------------------------------------------------------------------
-- trip_events (audit append-only)
-- ---------------------------------------------------------------------------
CREATE TABLE public.trip_events (
  id BIGSERIAL PRIMARY KEY,
  trip_id UUID NOT NULL REFERENCES public.trips (id) ON DELETE CASCADE,
  "type" TEXT NOT NULL,
  payload JSONB NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_trip_events_trip_created ON public.trip_events (trip_id, created_at DESC);

COMMENT ON TABLE public.trip_events IS
  'Journal append-only (geofence_entered, eta_missed, user_ack, alert_sent, …).';

COMMENT ON COLUMN public.trip_events."type" IS
  'Type d’événement d’audit (texte libre côté appli).';

-- ---------------------------------------------------------------------------
-- device_tokens
-- ---------------------------------------------------------------------------
CREATE TABLE public.device_tokens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid (),
  user_id UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  fcm_token TEXT NOT NULL,
  platform TEXT CHECK (
    platform IS NULL
    OR platform IN ('android', 'ios', 'web')
  ),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (user_id, fcm_token)
);

CREATE INDEX idx_device_tokens_user_id ON public.device_tokens (user_id);

-- ---------------------------------------------------------------------------
-- outbound_messages (traçabilité Twilio / providers)
-- ---------------------------------------------------------------------------
CREATE TABLE public.outbound_messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid (),
  trip_id UUID NOT NULL REFERENCES public.trips (id) ON DELETE CASCADE,
  channel TEXT NOT NULL,
  provider_message_id TEXT,
  status public.nsera_outbound_message_status NOT NULL DEFAULT 'queued',
  body TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_outbound_messages_trip_created ON public.outbound_messages (trip_id, created_at DESC);

CREATE INDEX idx_outbound_messages_status ON public.outbound_messages (status)
WHERE
  status IN ('queued', 'sent');

-- ---------------------------------------------------------------------------
-- Trigger : ligne profiles à l’inscription Auth
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.nsera_handle_new_auth_user ()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (id)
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
-- updated_at device_tokens
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.nsera_set_updated_at ()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END;
$$;

CREATE TRIGGER tr_device_tokens_updated_at
BEFORE UPDATE ON public.device_tokens
FOR EACH ROW
EXECUTE PROCEDURE public.nsera_set_updated_at ();

-- ---------------------------------------------------------------------------
-- RLS
-- ---------------------------------------------------------------------------
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.destinations ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.trusted_contacts ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.trips ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.trip_events ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.device_tokens ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.outbound_messages ENABLE ROW LEVEL SECURITY;

-- profiles : la ligne utilisateur est identifiée par id = auth.uid()
CREATE POLICY profiles_select_own ON public.profiles FOR SELECT
  USING (id = (SELECT auth.uid()));

CREATE POLICY profiles_insert_own ON public.profiles FOR INSERT
  WITH CHECK (id = (SELECT auth.uid()));

CREATE POLICY profiles_update_own ON public.profiles FOR UPDATE
  USING (id = (SELECT auth.uid()))
  WITH CHECK (id = (SELECT auth.uid()));

CREATE POLICY profiles_delete_own ON public.profiles FOR DELETE
  USING (id = (SELECT auth.uid()));

-- destinations
CREATE POLICY destinations_all_own ON public.destinations FOR ALL
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (user_id = (SELECT auth.uid()));

-- trusted_contacts
CREATE POLICY trusted_contacts_all_own ON public.trusted_contacts FOR ALL
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (user_id = (SELECT auth.uid()));

-- trips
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

-- trip_events : via trajet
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

-- device_tokens
CREATE POLICY device_tokens_all_own ON public.device_tokens FOR ALL
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (user_id = (SELECT auth.uid()));

-- outbound_messages : via trajet
CREATE POLICY outbound_messages_select_own ON public.outbound_messages FOR SELECT
  USING (
    EXISTS (
      SELECT 1
      FROM public.trips t
      WHERE
        t.id = outbound_messages.trip_id
        AND t.user_id = (SELECT auth.uid())
    )
  );

CREATE POLICY outbound_messages_insert_own ON public.outbound_messages FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.trips t
      WHERE
        t.id = outbound_messages.trip_id
        AND t.user_id = (SELECT auth.uid())
    )
  );

CREATE POLICY outbound_messages_update_own ON public.outbound_messages FOR UPDATE
  USING (
    EXISTS (
      SELECT 1
      FROM public.trips t
      WHERE
        t.id = outbound_messages.trip_id
        AND t.user_id = (SELECT auth.uid())
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.trips t
      WHERE
        t.id = outbound_messages.trip_id
        AND t.user_id = (SELECT auth.uid())
    )
  );

CREATE POLICY outbound_messages_delete_own ON public.outbound_messages FOR DELETE
  USING (
    EXISTS (
      SELECT 1
      FROM public.trips t
      WHERE
        t.id = outbound_messages.trip_id
        AND t.user_id = (SELECT auth.uid())
    )
  );

-- ---------------------------------------------------------------------------
-- Grants (rôle client Supabase)
-- ---------------------------------------------------------------------------
GRANT USAGE ON SCHEMA public TO authenticated;

GRANT USAGE ON TYPE public.nsera_preferred_channel TO authenticated;

GRANT USAGE ON TYPE public.nsera_trip_status TO authenticated;

GRANT USAGE ON TYPE public.nsera_outbound_message_status TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.profiles TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.destinations TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.trusted_contacts TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.trips TO authenticated;

GRANT SELECT, INSERT ON public.trip_events TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.device_tokens TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.outbound_messages TO authenticated;

GRANT USAGE, SELECT ON SEQUENCE public.trip_events_id_seq TO authenticated;
