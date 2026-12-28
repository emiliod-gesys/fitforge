-- Grupos para ordenar rutinas. Solo los planes de pago pueden crearlos
-- y asignar rutinas. Si el plan vuelve a gratis, los grupos siguen visibles
-- pero ya no se pueden crear ni reasignar.

CREATE OR REPLACE FUNCTION public.current_user_has_paid_plan()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.profiles p
    WHERE p.id = (SELECT auth.uid())
      AND coalesce(p.subscription_tier, 'free') IN ('gymrat', 'gymrat_pro')
      AND NOT (
        p.subscription_source = 'courtesy'
        AND p.subscription_expires_at IS NOT NULL
        AND p.subscription_expires_at <= NOW()
      )
  );
$$;

REVOKE ALL ON FUNCTION public.current_user_has_paid_plan() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.current_user_has_paid_plan() TO authenticated, service_role;

CREATE TABLE IF NOT EXISTS public.routine_groups (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name text NOT NULL,
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT routine_groups_name_length CHECK (char_length(btrim(name)) BETWEEN 1 AND 40)
);

CREATE INDEX IF NOT EXISTS routine_groups_user_sort_idx
  ON public.routine_groups (user_id, sort_order, created_at);

CREATE UNIQUE INDEX IF NOT EXISTS routine_groups_user_name_uidx
  ON public.routine_groups (user_id, lower(btrim(name)));

ALTER TABLE public.routines
  ADD COLUMN IF NOT EXISTS group_id uuid REFERENCES public.routine_groups(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS routines_group_id_idx
  ON public.routines (group_id)
  WHERE group_id IS NOT NULL;

ALTER TABLE public.routine_groups ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS routine_groups_select_own ON public.routine_groups;
CREATE POLICY routine_groups_select_own
  ON public.routine_groups
  FOR SELECT
  TO authenticated
  USING ((SELECT auth.uid()) = user_id);

DROP POLICY IF EXISTS routine_groups_insert_paid ON public.routine_groups;
CREATE POLICY routine_groups_insert_paid
  ON public.routine_groups
  FOR INSERT
  TO authenticated
  WITH CHECK (
    (SELECT auth.uid()) = user_id
    AND (SELECT public.current_user_has_paid_plan())
  );

DROP POLICY IF EXISTS routine_groups_update_paid ON public.routine_groups;
CREATE POLICY routine_groups_update_paid
  ON public.routine_groups
  FOR UPDATE
  TO authenticated
  USING (
    (SELECT auth.uid()) = user_id
    AND (SELECT public.current_user_has_paid_plan())
  )
  WITH CHECK (
    (SELECT auth.uid()) = user_id
    AND (SELECT public.current_user_has_paid_plan())
  );

DROP POLICY IF EXISTS routine_groups_delete_own ON public.routine_groups;
CREATE POLICY routine_groups_delete_own
  ON public.routine_groups
  FOR DELETE
  TO authenticated
  USING ((SELECT auth.uid()) = user_id);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.routine_groups TO authenticated;
GRANT ALL ON public.routine_groups TO service_role;

CREATE OR REPLACE FUNCTION public.enforce_routine_group_limit()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = public
AS $$
BEGIN
  IF (
    SELECT count(*) FROM public.routine_groups g WHERE g.user_id = NEW.user_id
  ) >= 20 THEN
    RAISE EXCEPTION 'routine_group_limit';
  END IF;
  NEW.name := btrim(NEW.name);
  NEW.updated_at := now();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS routine_groups_limit ON public.routine_groups;
CREATE TRIGGER routine_groups_limit
  BEFORE INSERT ON public.routine_groups
  FOR EACH ROW
  EXECUTE FUNCTION public.enforce_routine_group_limit();

CREATE OR REPLACE FUNCTION public.touch_routine_group_name()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = public
AS $$
BEGIN
  NEW.name := btrim(NEW.name);
  NEW.updated_at := now();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS routine_groups_touch ON public.routine_groups;
CREATE TRIGGER routine_groups_touch
  BEFORE UPDATE ON public.routine_groups
  FOR EACH ROW
  EXECUTE FUNCTION public.touch_routine_group_name();

CREATE OR REPLACE FUNCTION public.enforce_routine_group_assignment()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = public
AS $$
BEGIN
  IF TG_OP = 'UPDATE' AND NEW.group_id IS NOT DISTINCT FROM OLD.group_id THEN
    RETURN NEW;
  END IF;

  IF NEW.group_id IS NULL THEN
    RETURN NEW;
  END IF;

  IF coalesce(NEW.is_hyrox_system, false) OR coalesce(NEW.is_runner_system, false) THEN
    RAISE EXCEPTION 'system_routine_cannot_join_group';
  END IF;

  IF NOT public.current_user_has_paid_plan() THEN
    RAISE EXCEPTION 'routine_groups_require_plan';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM public.routine_groups g
    WHERE g.id = NEW.group_id
      AND g.user_id = NEW.user_id
  ) THEN
    RAISE EXCEPTION 'routine_group_not_found';
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS routines_group_assignment ON public.routines;
CREATE TRIGGER routines_group_assignment
  BEFORE INSERT OR UPDATE OF group_id ON public.routines
  FOR EACH ROW
  EXECUTE FUNCTION public.enforce_routine_group_assignment();

REVOKE ALL ON FUNCTION public.enforce_routine_group_limit() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.touch_routine_group_name() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.enforce_routine_group_assignment() FROM PUBLIC, anon, authenticated;
