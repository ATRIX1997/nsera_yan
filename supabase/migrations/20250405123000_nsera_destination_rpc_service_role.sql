-- RPC destinations : PostGIS geography via SECURITY DEFINER (appelées par l’API Nest avec la clé service_role).
-- L’API impose toujours p_user_id = sub JWT ; ne jamais exposer ces RPC au client mobile avec un user_id arbitraire.

CREATE OR REPLACE FUNCTION public.nsera_dest_insert (
  p_user_id uuid,
  p_name text,
  p_lng double precision,
  p_lat double precision
) RETURNS TABLE (
  id uuid,
  user_id uuid,
  name text,
  lng double precision,
  lat double precision,
  created_at timestamptz,
  updated_at timestamptz
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  RETURN QUERY
  INSERT INTO public.destinations (user_id, name, coords)
    VALUES (
      p_user_id,
      p_name,
      ST_SetSRID(ST_MakePoint(p_lng, p_lat), 4326)::geography
    )
  RETURNING
    destinations.id,
    destinations.user_id,
    destinations.name,
    ST_X (destinations.coords::geometry),
    ST_Y (destinations.coords::geometry),
    destinations.created_at,
    destinations.updated_at;
END;
$$;

CREATE OR REPLACE FUNCTION public.nsera_dest_update (
  p_user_id uuid,
  p_id uuid,
  p_name text,
  p_lng double precision,
  p_lat double precision
) RETURNS TABLE (
  id uuid,
  user_id uuid,
  name text,
  lng double precision,
  lat double precision,
  created_at timestamptz,
  updated_at timestamptz
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  UPDATE public.destinations d
  SET
    name = p_name,
    coords = ST_SetSRID(ST_MakePoint(p_lng, p_lat), 4326)::geography,
    updated_at = now()
  WHERE
    d.id = p_id
    AND d.user_id = p_user_id;

  RETURN QUERY
  SELECT
    d.id,
    d.user_id,
    d.name,
    ST_X (d.coords::geometry),
    ST_Y (d.coords::geometry),
    d.created_at,
    d.updated_at
  FROM
    public.destinations d
  WHERE
    d.id = p_id
    AND d.user_id = p_user_id;
END;
$$;

REVOKE ALL ON FUNCTION public.nsera_dest_insert (uuid, text, double precision, double precision) FROM PUBLIC;

REVOKE ALL ON FUNCTION public.nsera_dest_update (uuid, uuid, text, double precision, double precision) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION public.nsera_dest_insert (uuid, text, double precision, double precision) TO service_role;

GRANT EXECUTE ON FUNCTION public.nsera_dest_update (uuid, uuid, text, double precision, double precision) TO service_role;

COMMENT ON FUNCTION public.nsera_dest_insert IS
  'Insert destination ; appel serveur uniquement (service_role), p_user_id doit être le sub JWT vérifié.';

COMMENT ON FUNCTION public.nsera_dest_update IS
  'Mise à jour destination ; appel serveur uniquement (service_role), p_user_id doit être le sub JWT vérifié.';
