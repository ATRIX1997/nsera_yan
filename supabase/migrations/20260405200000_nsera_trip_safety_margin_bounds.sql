-- Alignement API N'Sera : marge de sécurité 1–180 minutes (DSTF).

ALTER TABLE public.trips
DROP CONSTRAINT IF EXISTS trips_safety_margin_minutes_check;

ALTER TABLE public.trips
ADD CONSTRAINT trips_safety_margin_minutes_check CHECK (
  safety_margin_minutes >= 1
  AND safety_margin_minutes <= 180
);
