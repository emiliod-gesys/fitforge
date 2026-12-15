-- Once onboarding is finished, a normal profile update cannot replace the
-- training preferences. Older installs reopen onboarding when the profile
-- fails to load and then save the form defaults (hypertrophy, intermediate,
-- moderate activity) over the account. Intentional edits go through
-- set_training_preferences, which runs as the function owner.

CREATE OR REPLACE FUNCTION public.protect_training_preferences()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF TG_OP <> 'UPDATE' THEN
    RETURN NEW;
  END IF;
  IF current_user IN ('authenticated', 'anon')
     AND OLD.onboarding_completed_at IS NOT NULL THEN
    NEW.onboarding_completed_at := OLD.onboarding_completed_at;
    NEW.fitness_goal := OLD.fitness_goal;
    NEW.experience_level := OLD.experience_level;
    NEW.activity_level := OLD.activity_level;
    NEW.calorie_adjustment_pct := OLD.calorie_adjustment_pct;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS profiles_protect_training_preferences ON public.profiles;
CREATE TRIGGER profiles_protect_training_preferences
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW
  EXECUTE FUNCTION public.protect_training_preferences();

CREATE OR REPLACE FUNCTION public.set_training_preferences(
  p_fitness_goal text DEFAULT NULL,
  p_set_fitness_goal boolean DEFAULT false,
  p_experience_level text DEFAULT NULL,
  p_set_experience boolean DEFAULT false,
  p_activity_level text DEFAULT NULL,
  p_set_activity boolean DEFAULT false,
  p_calorie_adjustment_pct integer DEFAULT NULL,
  p_set_calorie_adjustment boolean DEFAULT false
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_id uuid := auth.uid();
  v_goal text;
  v_experience text;
BEGIN
  IF v_id IS NULL THEN
    RAISE EXCEPTION 'not authenticated';
  END IF;

  v_goal := CASE p_fitness_goal
    WHEN 'Hypertrophy' THEN 'Hipertrofia'
    WHEN 'Strength' THEN 'Fuerza'
    WHEN 'Fat loss' THEN 'Pérdida de grasa'
    WHEN 'Endurance' THEN 'Resistencia'
    WHEN 'Maintenance' THEN 'Mantenimiento'
    ELSE NULLIF(btrim(p_fitness_goal), '')
  END;

  v_experience := CASE lower(btrim(coalesce(p_experience_level, '')))
    WHEN 'beginner' THEN 'principiante'
    WHEN 'intermediate' THEN 'intermedio'
    WHEN 'advanced' THEN 'avanzado'
    WHEN 'principiante' THEN 'principiante'
    WHEN 'intermedio' THEN 'intermedio'
    WHEN 'avanzado' THEN 'avanzado'
    ELSE NULL
  END;

  IF p_set_fitness_goal AND v_goal IS NOT NULL AND v_goal NOT IN (
    'Hipertrofia', 'Fuerza', 'Pérdida de grasa', 'Resistencia', 'Mantenimiento'
  ) THEN
    RAISE EXCEPTION 'invalid fitness goal';
  END IF;

  IF p_set_experience AND v_experience IS NULL THEN
    RAISE EXCEPTION 'invalid experience level';
  END IF;

  IF p_set_activity AND p_activity_level NOT IN ('sedentary', 'moderate', 'high') THEN
    RAISE EXCEPTION 'invalid activity level';
  END IF;

  IF p_set_calorie_adjustment
     AND p_calorie_adjustment_pct IS NOT NULL
     AND p_calorie_adjustment_pct NOT BETWEEN -35 AND 35 THEN
    RAISE EXCEPTION 'invalid calorie adjustment';
  END IF;

  UPDATE public.profiles
  SET
    fitness_goal = CASE
      WHEN p_set_fitness_goal THEN v_goal
      ELSE fitness_goal
    END,
    experience_level = CASE
      WHEN p_set_experience THEN v_experience
      ELSE experience_level
    END,
    activity_level = CASE
      WHEN p_set_activity THEN p_activity_level
      ELSE activity_level
    END,
    calorie_adjustment_pct = CASE
      WHEN p_set_calorie_adjustment THEN p_calorie_adjustment_pct
      ELSE calorie_adjustment_pct
    END,
    updated_at = now()
  WHERE id = v_id;
END;
$$;

REVOKE ALL ON FUNCTION public.set_training_preferences(text, boolean, text, boolean, text, boolean, integer, boolean)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.set_training_preferences(text, boolean, text, boolean, text, boolean, integer, boolean)
  TO authenticated;

NOTIFY pgrst, 'reload schema';
