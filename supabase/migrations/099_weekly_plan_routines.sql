-- Marca las rutinas que armó el plan semanal para poder reemplazarlas
-- la próxima vez, sin borrar las que el usuario creó a mano.

ALTER TABLE public.routines
  ADD COLUMN IF NOT EXISTS is_weekly_plan boolean NOT NULL DEFAULT false;

COMMENT ON COLUMN public.routines.is_weekly_plan IS
  'True when the weekly training plan created this routine. A new plan deletes these rows first.';
