-- Al borrar un grupo se borran también las rutinas que contiene.

ALTER TABLE public.routines
  DROP CONSTRAINT IF EXISTS routines_group_id_fkey;

ALTER TABLE public.routines
  ADD CONSTRAINT routines_group_id_fkey
  FOREIGN KEY (group_id) REFERENCES public.routine_groups(id) ON DELETE CASCADE;
