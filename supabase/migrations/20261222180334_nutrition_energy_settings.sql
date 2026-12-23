-- Preferencias nutricionales, potencia de bici y confianza de la estimación.
-- No reescribe entrenamientos ni perfiles existentes.

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS resting_energy_method text NOT NULL DEFAULT 'mifflin',
  ADD COLUMN IF NOT EXISTS non_training_steps integer,
  ADD COLUMN IF NOT EXISTS physical_work text NOT NULL DEFAULT 'none',
  ADD COLUMN IF NOT EXISTS workout_credit_pct integer NOT NULL DEFAULT 100,
  ADD COLUMN IF NOT EXISTS adaptive_tdee_kcal integer,
  ADD COLUMN IF NOT EXISTS adaptive_applied_at timestamptz;

ALTER TABLE public.workouts
  ADD COLUMN IF NOT EXISTS calorie_confidence_pct integer;

ALTER TABLE public.workout_sets
  ADD COLUMN IF NOT EXISTS power_watts numeric;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'profiles_resting_energy_method_check'
  ) THEN
    ALTER TABLE public.profiles
      ADD CONSTRAINT profiles_resting_energy_method_check
      CHECK (resting_energy_method IN ('mifflin', 'katch', 'cunningham'));
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'profiles_non_training_steps_check'
  ) THEN
    ALTER TABLE public.profiles
      ADD CONSTRAINT profiles_non_training_steps_check
      CHECK (non_training_steps IS NULL OR non_training_steps BETWEEN 0 AND 50000);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'profiles_physical_work_check'
  ) THEN
    ALTER TABLE public.profiles
      ADD CONSTRAINT profiles_physical_work_check
      CHECK (physical_work IN ('none', 'moderate', 'heavy'));
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'profiles_workout_credit_pct_check'
  ) THEN
    ALTER TABLE public.profiles
      ADD CONSTRAINT profiles_workout_credit_pct_check
      CHECK (workout_credit_pct BETWEEN -1 AND 100);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'profiles_adaptive_tdee_kcal_check'
  ) THEN
    ALTER TABLE public.profiles
      ADD CONSTRAINT profiles_adaptive_tdee_kcal_check
      CHECK (adaptive_tdee_kcal IS NULL OR adaptive_tdee_kcal BETWEEN 1100 AND 6000);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'workouts_calorie_confidence_pct_check'
  ) THEN
    ALTER TABLE public.workouts
      ADD CONSTRAINT workouts_calorie_confidence_pct_check
      CHECK (calorie_confidence_pct IS NULL OR calorie_confidence_pct BETWEEN 0 AND 100);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'workout_sets_power_watts_check'
  ) THEN
    ALTER TABLE public.workout_sets
      ADD CONSTRAINT workout_sets_power_watts_check
      CHECK (power_watts IS NULL OR (power_watts >= 1 AND power_watts <= 2500));
  END IF;
END $$;

CREATE OR REPLACE FUNCTION public.protect_training_preferences()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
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
    NEW.resting_energy_method := OLD.resting_energy_method;
    NEW.non_training_steps := OLD.non_training_steps;
    NEW.physical_work := OLD.physical_work;
    NEW.workout_credit_pct := OLD.workout_credit_pct;
    NEW.adaptive_tdee_kcal := OLD.adaptive_tdee_kcal;
    NEW.adaptive_applied_at := OLD.adaptive_applied_at;
  END IF;
  RETURN NEW;
END;
$$;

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
    WHEN 'Body recomposition' THEN 'Recomposición corporal'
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
    'Hipertrofia', 'Fuerza', 'Pérdida de grasa', 'Recomposición corporal',
    'Resistencia', 'Mantenimiento'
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
    fitness_goal = CASE WHEN p_set_fitness_goal THEN v_goal ELSE fitness_goal END,
    experience_level = CASE WHEN p_set_experience THEN v_experience ELSE experience_level END,
    activity_level = CASE WHEN p_set_activity THEN p_activity_level ELSE activity_level END,
    calorie_adjustment_pct = CASE
      WHEN p_set_calorie_adjustment THEN p_calorie_adjustment_pct
      ELSE calorie_adjustment_pct
    END,
    updated_at = now()
  WHERE id = v_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.set_nutrition_preferences(
  p_resting_energy_method text DEFAULT NULL,
  p_non_training_steps integer DEFAULT NULL,
  p_physical_work text DEFAULT NULL,
  p_workout_credit_pct integer DEFAULT NULL,
  p_clear_adaptive boolean DEFAULT false
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_id uuid := auth.uid();
BEGIN
  IF v_id IS NULL THEN
    RAISE EXCEPTION 'not authenticated';
  END IF;

  IF p_resting_energy_method IS NOT NULL
     AND p_resting_energy_method NOT IN ('mifflin', 'katch', 'cunningham') THEN
    RAISE EXCEPTION 'invalid resting energy method';
  END IF;
  IF p_non_training_steps IS NOT NULL
     AND p_non_training_steps NOT BETWEEN 0 AND 50000 THEN
    RAISE EXCEPTION 'invalid step count';
  END IF;
  IF p_physical_work IS NOT NULL
     AND p_physical_work NOT IN ('none', 'moderate', 'heavy') THEN
    RAISE EXCEPTION 'invalid physical work';
  END IF;
  IF p_workout_credit_pct IS NOT NULL
     AND p_workout_credit_pct NOT BETWEEN -1 AND 100 THEN
    RAISE EXCEPTION 'invalid workout credit';
  END IF;

  UPDATE public.profiles
  SET
    resting_energy_method = COALESCE(p_resting_energy_method, resting_energy_method),
    non_training_steps = CASE
      WHEN p_clear_adaptive AND p_resting_energy_method IS NULL THEN non_training_steps
      WHEN p_resting_energy_method IS NULL AND p_physical_work IS NULL
           AND p_workout_credit_pct IS NULL THEN non_training_steps
      ELSE p_non_training_steps
    END,
    physical_work = COALESCE(p_physical_work, physical_work),
    workout_credit_pct = COALESCE(p_workout_credit_pct, workout_credit_pct),
    adaptive_tdee_kcal = CASE WHEN p_clear_adaptive THEN NULL ELSE adaptive_tdee_kcal END,
    adaptive_applied_at = CASE WHEN p_clear_adaptive THEN NULL ELSE adaptive_applied_at END,
    updated_at = now()
  WHERE id = v_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.apply_adaptive_maintenance(p_maintenance_kcal integer)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_id uuid := auth.uid();
  v_age integer;
  v_applied timestamptz;
BEGIN
  IF v_id IS NULL THEN
    RAISE EXCEPTION 'not authenticated';
  END IF;
  IF p_maintenance_kcal IS NULL OR p_maintenance_kcal NOT BETWEEN 1100 AND 6000 THEN
    RAISE EXCEPTION 'invalid maintenance';
  END IF;

  SELECT
    CASE
      WHEN date_of_birth IS NOT NULL THEN EXTRACT(YEAR FROM age(CURRENT_DATE, date_of_birth))::int
      ELSE age
    END,
    adaptive_applied_at
  INTO v_age, v_applied
  FROM public.profiles
  WHERE id = v_id;

  IF v_age IS NOT NULL AND v_age < 18 THEN
    RAISE EXCEPTION 'adaptive maintenance is for adults';
  END IF;
  IF v_applied IS NOT NULL AND v_applied > now() - interval '7 days' THEN
    RAISE EXCEPTION 'adaptive adjustment too soon';
  END IF;

  UPDATE public.profiles
  SET
    adaptive_tdee_kcal = p_maintenance_kcal,
    adaptive_applied_at = now(),
    updated_at = now()
  WHERE id = v_id;
END;
$$;

REVOKE ALL ON FUNCTION public.set_nutrition_preferences(text, integer, text, integer, boolean)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_nutrition_preferences(text, integer, text, integer, boolean)
  TO authenticated;

REVOKE ALL ON FUNCTION public.apply_adaptive_maintenance(integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.apply_adaptive_maintenance(integer) TO authenticated;

CREATE OR REPLACE FUNCTION public.get_friend_milestone_data(p_friend_id uuid)
RETURNS json
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_result JSON;
BEGIN
  IF auth.uid() IS NULL OR NOT public.is_friend_with(p_friend_id) THEN
    RETURN NULL;
  END IF;

  SELECT json_build_object(
    'workouts', COALESCE((
      SELECT json_agg(
        json_build_object(
          'duration_minutes', w.duration_minutes,
          'total_volume', w.total_volume,
          'active_calories_kcal', w.active_calories_kcal
        )
        ORDER BY w.completed_at DESC
      )
      FROM public.workouts w
      WHERE w.user_id = p_friend_id
        AND w.completed_at IS NOT NULL
    ), '[]'::json),
    'total_reps', COALESCE((
      SELECT SUM(ws.reps)::bigint
      FROM public.workout_sets ws
      JOIN public.workout_exercises we ON we.id = ws.workout_exercise_id
      JOIN public.workouts w ON w.id = we.workout_id
      WHERE w.user_id = p_friend_id
        AND w.completed_at IS NOT NULL
        AND ws.completed = TRUE
        AND COALESCE(ws.logging_type, 'strength') = 'strength'
    ), 0),
    'total_distance_meters', COALESCE((
      SELECT SUM(ws.distance_meters)::double precision
      FROM public.workout_sets ws
      JOIN public.workout_exercises we ON we.id = ws.workout_exercise_id
      JOIN public.workouts w ON w.id = we.workout_id
      WHERE w.user_id = p_friend_id
        AND w.completed_at IS NOT NULL
        AND ws.completed = TRUE
        AND ws.logging_type = 'cardio'
        AND ws.distance_meters IS NOT NULL
        AND ws.distance_meters > 0
    ), 0)
  )
  INTO v_result;

  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION public.food_day_calorie_budget(
  p_user UUID,
  p_day DATE,
  p_offset_minutes INTEGER
)
RETURNS INTEGER
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_weight NUMERIC;
  v_height NUMERIC;
  v_age INTEGER;
  v_gender TEXT;
  v_activity TEXT;
  v_goal TEXT;
  v_pct INTEGER;
  v_method TEXT;
  v_steps INTEGER;
  v_work TEXT;
  v_credit INTEGER;
  v_adaptive INTEGER;
  v_applied TIMESTAMPTZ;
  v_fat NUMERIC;
  v_fat_at TIMESTAMPTZ;
  v_bmr NUMERIC;
  v_factor NUMERIC;
  v_tdee INTEGER;
  v_base INTEGER;
  v_burn INTEGER := 0;
  v_manual INTEGER := 0;
  v_conf INTEGER;
  v_kcal INTEGER;
  v_share INTEGER;
  v_start TIMESTAMPTZ;
  v_end TIMESTAMPTZ;
  v_youth BOOLEAN := false;
  v_deficit BOOLEAN := false;
  r RECORD;
BEGIN
  v_start := (p_day::timestamp - make_interval(mins => p_offset_minutes)) AT TIME ZONE 'UTC';
  v_end := ((p_day + 1)::timestamp - make_interval(mins => p_offset_minutes)) AT TIME ZONE 'UTC';

  SELECT bm.value INTO v_weight
  FROM public.body_measurements bm
  WHERE bm.user_id = p_user AND bm.type = 'weight' AND bm.value > 20
  ORDER BY bm.measured_at DESC
  LIMIT 1;

  SELECT bm.value, bm.measured_at INTO v_fat, v_fat_at
  FROM public.body_measurements bm
  WHERE bm.user_id = p_user
    AND bm.type = 'body_fat'
    AND bm.value BETWEEN 3 AND 65
    AND bm.measured_at < v_end
  ORDER BY bm.measured_at DESC
  LIMIT 1;

  IF v_fat_at IS NULL
     OR (p_day - (v_fat_at AT TIME ZONE 'UTC')::date) > 60
     OR (p_day - (v_fat_at AT TIME ZONE 'UTC')::date) < 0 THEN
    v_fat := NULL;
  END IF;

  SELECT
    COALESCE(v_weight, p.body_weight),
    p.height_cm,
    CASE
      WHEN p.date_of_birth IS NOT NULL THEN
        EXTRACT(YEAR FROM age(p_day, p.date_of_birth))::int
      ELSE p.age
    END,
    p.gender,
    p.activity_level,
    p.fitness_goal,
    p.calorie_adjustment_pct,
    p.resting_energy_method,
    p.non_training_steps,
    p.physical_work,
    p.workout_credit_pct,
    p.adaptive_tdee_kcal,
    p.adaptive_applied_at
  INTO
    v_weight, v_height, v_age, v_gender, v_activity, v_goal, v_pct,
    v_method, v_steps, v_work, v_credit, v_adaptive, v_applied
  FROM public.profiles p
  WHERE p.id = p_user;

  v_youth := v_age IS NOT NULL AND v_age < 18;
  v_deficit := lower(COALESCE(v_goal, '')) ~ '(pérdida|perdida|fat|grasa)';

  IF v_youth THEN
    IF v_weight IS NULL OR v_weight <= 20
       OR v_height IS NULL OR v_height < 100
       OR v_age < 13
       OR v_gender IS NULL THEN
      RETURN 2200;
    END IF;
    v_bmr := CASE v_activity
      WHEN 'sedentary' THEN
        CASE WHEN v_gender = 'female'
          THEN 55.59 + 8.43 * v_height + 17.07 * v_weight - 22.25 * v_age + CASE WHEN v_age = 13 THEN 30 ELSE 20 END
          ELSE -447.51 + 13.01 * v_height + 13.15 * v_weight + 3.68 * v_age + CASE WHEN v_age = 13 THEN 25 ELSE 20 END
        END
      WHEN 'high' THEN
        CASE WHEN v_gender = 'female'
          THEN -189.55 + 11.74 * v_height + 18.34 * v_weight - 22.25 * v_age + CASE WHEN v_age = 13 THEN 30 ELSE 20 END
          ELSE -388.19 + 12.66 * v_height + 20.46 * v_weight + 3.68 * v_age + CASE WHEN v_age = 13 THEN 25 ELSE 20 END
        END
      ELSE
        CASE WHEN v_gender = 'female'
          THEN -297.54 + 12.77 * v_height + 14.73 * v_weight - 22.25 * v_age + CASE WHEN v_age = 13 THEN 30 ELSE 20 END
          ELSE 19.12 + 8.62 * v_height + 20.28 * v_weight + 3.68 * v_age + CASE WHEN v_age = 13 THEN 25 ELSE 20 END
        END
    END;
    IF v_gender NOT IN ('male', 'female') THEN
      v_bmr := (
        CASE v_activity
          WHEN 'sedentary' THEN -447.51 + 13.01 * v_height + 13.15 * v_weight
          WHEN 'high' THEN -388.19 + 12.66 * v_height + 20.46 * v_weight
          ELSE 19.12 + 8.62 * v_height + 20.28 * v_weight
        END + 3.68 * v_age + CASE WHEN v_age = 13 THEN 25 ELSE 20 END
        +
        CASE v_activity
          WHEN 'sedentary' THEN 55.59 + 8.43 * v_height + 17.07 * v_weight
          WHEN 'high' THEN -189.55 + 11.74 * v_height + 18.34 * v_weight
          ELSE -297.54 + 12.77 * v_height + 14.73 * v_weight
        END - 22.25 * v_age + CASE WHEN v_age = 13 THEN 30 ELSE 20 END
      ) / 2;
    END IF;
    RETURN ROUND(v_bmr);
  END IF;

  IF v_adaptive IS NOT NULL
     AND (v_applied IS NULL OR (v_applied AT TIME ZONE 'UTC')::date <= p_day) THEN
    v_base := v_adaptive;
    IF v_pct IS NULL OR NOT (
      CASE
        WHEN v_deficit THEN v_pct BETWEEN -25 AND -5
        WHEN lower(COALESCE(v_goal, '')) ~ '(fuerza|strength)' THEN v_pct BETWEEN 0 AND 15
        WHEN lower(COALESCE(v_goal, '')) ~ '(hipertrofia|hypertrophy)' THEN v_pct BETWEEN 3 AND 15
        ELSE v_pct BETWEEN -5 AND 5
      END
    ) THEN
      v_pct := CASE
        WHEN v_deficit THEN -15
        WHEN lower(COALESCE(v_goal, '')) ~ '(hipertrofia|hypertrophy|fuerza|strength)' THEN 8
        ELSE 0
      END;
    END IF;
    RETURN GREATEST(1200, LEAST(6000, ROUND(v_base * (1 + v_pct / 100.0))));
  END IF;

  IF v_weight IS NULL OR v_weight <= 20 OR v_age IS NULL OR v_age < 18 THEN
    v_base := 2200;
  ELSE
    IF v_method IN ('katch', 'cunningham') AND v_fat IS NOT NULL THEN
      v_bmr := CASE v_method
        WHEN 'katch' THEN 370 + 21.6 * (v_weight * (1 - v_fat / 100.0))
        ELSE 500 + 22 * (v_weight * (1 - v_fat / 100.0))
      END;
    ELSIF v_height IS NULL OR v_height < 100 OR v_gender IS NULL THEN
      v_base := 2200;
      v_bmr := NULL;
    ELSE
      v_bmr := 10 * v_weight + 6.25 * v_height - 5 * v_age
        + CASE v_gender
            WHEN 'male' THEN 5
            WHEN 'female' THEN -161
            ELSE -78
          END;
    END IF;

    IF v_bmr IS NOT NULL THEN
      IF v_steps IS NULL THEN
        v_factor := CASE v_activity
          WHEN 'sedentary' THEN 1.2
          WHEN 'high' THEN 1.6
          ELSE 1.4
        END;
      ELSE
        v_factor := 1.2 + GREATEST(0, LEAST(13500, v_steps - 2000)) / 25000.0;
      END IF;
      v_factor := v_factor + CASE v_work
        WHEN 'moderate' THEN 0.06
        WHEN 'heavy' THEN 0.12
        ELSE 0
      END;
      v_factor := GREATEST(1.2, LEAST(1.85, v_factor));
      v_tdee := ROUND(v_bmr * v_factor);
      IF v_pct IS NULL OR NOT (
        CASE
          WHEN v_deficit THEN v_pct BETWEEN -25 AND -5
          WHEN lower(COALESCE(v_goal, '')) ~ '(fuerza|strength)' THEN v_pct BETWEEN 0 AND 15
          WHEN lower(COALESCE(v_goal, '')) ~ '(hipertrofia|hypertrophy)' THEN v_pct BETWEEN 3 AND 15
          ELSE v_pct BETWEEN -5 AND 5
        END
      ) THEN
        v_pct := CASE
          WHEN v_deficit THEN -15
          WHEN lower(COALESCE(v_goal, '')) ~ '(hipertrofia|hypertrophy|fuerza|strength)' THEN 8
          ELSE 0
        END;
      END IF;
      v_base := GREATEST(1200, LEAST(6000, ROUND(v_tdee * (1 + v_pct / 100.0))));
    END IF;
  END IF;

  FOR r IN
    SELECT GREATEST(COALESCE(w.active_calories_kcal, 0), 0) AS kcal,
           w.calorie_confidence_pct AS confidence
    FROM public.workouts w
    WHERE w.user_id = p_user
      AND w.completed_at >= v_start
      AND w.completed_at < v_end
  LOOP
    v_kcal := r.kcal;
    IF COALESCE(v_credit, 100) = -1 THEN
      v_conf := COALESCE(r.confidence, 60);
      v_share := CASE
        WHEN v_conf >= 80 THEN 100
        WHEN v_conf >= 55 THEN CASE WHEN v_deficit THEN 85 ELSE 95 END
        ELSE CASE WHEN v_deficit THEN 70 ELSE 85 END
      END;
    ELSE
      v_share := GREATEST(0, LEAST(100, COALESCE(v_credit, 100)));
    END IF;
    v_burn := v_burn + ROUND(v_kcal * v_share / 100.0);
  END LOOP;

  SELECT COALESCE(SUM(GREATEST(a.calories_kcal, 0)), 0)
    INTO v_manual
  FROM public.manual_activity_entries a
  WHERE a.user_id = p_user
    AND a.logged_at >= v_start
    AND a.logged_at < v_end;

  RETURN v_base + COALESCE(v_burn, 0) + COALESCE(v_manual, 0);
END;
$$;

REVOKE ALL ON FUNCTION public.set_training_preferences(text, boolean, text, boolean, text, boolean, integer, boolean)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_training_preferences(text, boolean, text, boolean, text, boolean, integer, boolean)
  TO authenticated;

REVOKE ALL ON FUNCTION public.food_day_calorie_budget(UUID, DATE, INTEGER)
  FROM PUBLIC, anon, authenticated;

NOTIFY pgrst, 'reload schema';
