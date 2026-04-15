-- Vue lecture + RPC écriture pour `destinations.geom` (PostGIS).
-- L’API Nest (service_role) appelle les RPC avec `p_user_id` = `sub` JWT vérifié côté serveur.

CREATE OR REPLACE VIEW public.v_destinations_latlng
WITH
  (security_invoker = TRUE) AS
SELECT
  d.id,
  d.user_id,
  d.name,
  d.address_text,
  ST_X (d.geom::geometry) AS lng,
  ST_Y (d.geom::geometry) AS lat,
  d.created_at
FROM
  public.destinations d;

COMMENT ON VIEW public.v_destinations_latlng IS
  'Lecture lat/lng dérivés de `geom` ; INSERT/UPDATE via RPC `nsera_destination_*`.';

GRANT SELECT ON public.v_destinations_latlng TO authenticated;

GRANT SELECT ON public.v_destinations_latlng TO service_role;

CREATE OR REPLACE FUNCTION public.nsera_destination_insert (
  p_user_id uuid,
  p_name text,
  p_lng double precision,
  p_lat double precision,
  p_address_text text
) RETURNS TABLE (
  id uuid,
  user_id uuid,
  name text,
  address_text text,
  lng double precision,
  lat double precision,
  created_at timestamptz
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  RETURN QUERY
  INSERT INTO public.destinations (user_id, name, geom, address_text)
    VALUES (
      p_user_id,
      p_name,
      ST_SetSRID(ST_MakePoint(p_lng, p_lat), 4326)::geography,
      p_address_text
    )
  RETURNING
    destinations.id,
    destinations.user_id,
    destinations.name,
    destinations.address_text,
    ST_X (destinations.geom::geometry),
    ST_Y (destinations.geom::geometry),
    destinations.created_at;
END;
$$;

CREATE OR REPLACE FUNCTION public.nsera_destination_update (
  p_user_id uuid,
  p_id uuid,
  p_name text,
  p_lng double precision,
  p_lat double precision,
  p_address_text text
) RETURNS TABLE (
  id uuid,
  user_id uuid,
  name text,
  address_text text,
  lng double precision,
  lat double precision,
  created_at timestamptz
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  UPDATE public.destinations d
  SET
    name = p_name,
    geom = ST_SetSRID(ST_MakePoint(p_lng, p_lat), 4326)::geography,
    address_text = p_address_text
  WHERE
    d.id = p_id
    AND d.user_id = p_user_id;

  RETURN QUERY
  SELECT
    d.id,
    d.user_id,
    d.name,
    d.address_text,
    ST_X (d.geom::geometry),
    ST_Y (d.geom::geometry),
    d.created_at
  FROM
    public.destinations d
  WHERE
    d.id = p_id
    AND d.user_id = p_user_id;
END;
$$;

REVOKE ALL ON FUNCTION public.nsera_destination_insert (uuid, text, double precision, double precision, text) FROM PUBLIC;

REVOKE ALL ON FUNCTION public.nsera_destination_update (uuid, uuid, text, double precision, double precision, text) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION public.nsera_destination_insert (uuid, text, double precision, double precision, text) TO service_role;

GRANT EXECUTE ON FUNCTION public.nsera_destination_update (uuid, uuid, text, double precision, double precision, text) TO service_role;
