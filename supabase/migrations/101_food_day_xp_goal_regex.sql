-- El objetivo "Pérdida de grasa" debe reconocer la é. La migración anterior
-- ya lo hace en el repo; esta deja la función remota igual.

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
  v_bmr NUMERIC;
  v_tdee INTEGER;
  v_base INTEGER;
  v_burn INTEGER;
  v_start TIMESTAMPTZ;
  v_end TIMESTAMPTZ;
BEGIN
  v_start := (p_day::timestamp - make_interval(mins => p_offset_minutes)) AT TIME ZONE 'UTC';
  v_end := ((p_day + 1)::timestamp - make_interval(mins => p_offset_minutes)) AT TIME ZONE 'UTC';

  SELECT bm.value INTO v_weight
  FROM public.body_measurements bm
  WHERE bm.user_id = p_user AND bm.type = 'weight' AND bm.value > 20
  ORDER BY bm.measured_at DESC
  LIMIT 1;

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
    p.calorie_adjustment_pct
  INTO v_weight, v_height, v_age, v_gender, v_activity, v_goal, v_pct
  FROM public.profiles p
  WHERE p.id = p_user;

  IF v_weight IS NULL OR v_weight <= 20
     OR v_height IS NULL OR v_height < 100
     OR v_age IS NULL OR v_age < 10
     OR v_gender IS NULL THEN
    v_base := 2200;
  ELSE
    v_bmr := 10 * v_weight + 6.25 * v_height - 5 * v_age
      + CASE v_gender
          WHEN 'male' THEN 5
          WHEN 'female' THEN -161
          ELSE -78
        END;
    v_tdee := ROUND(v_bmr * CASE v_activity
      WHEN 'sedentary' THEN 1.2
      WHEN 'high' THEN 1.725
      ELSE 1.55
    END);
    IF v_pct IS NULL THEN
      v_pct := CASE
        WHEN lower(COALESCE(v_goal, '')) ~ '(pérdida|perdida|fat|grasa)' THEN -15
        WHEN lower(COALESCE(v_goal, '')) ~ '(hipertrofia|hypertrophy|fuerza|strength)' THEN 8
        ELSE 0
      END;
    END IF;
    v_base := GREATEST(1200, LEAST(6000, ROUND(v_tdee * (1 + v_pct / 100.0))));
  END IF;

  SELECT COALESCE(SUM(GREATEST(COALESCE(w.active_calories_kcal, 0), 0)), 0)
    INTO v_burn
  FROM public.workouts w
  WHERE w.user_id = p_user
    AND w.completed_at >= v_start
    AND w.completed_at < v_end;

  SELECT v_burn + COALESCE(SUM(GREATEST(a.calories_kcal, 0)), 0)
    INTO v_burn
  FROM public.manual_activity_entries a
  WHERE a.user_id = p_user
    AND a.logged_at >= v_start
    AND a.logged_at < v_end;

  RETURN v_base + COALESCE(v_burn, 0);
END;
$$;

REVOKE ALL ON FUNCTION public.food_day_calorie_budget(UUID, DATE, INTEGER) FROM PUBLIC, anon, authenticated;
NOTIFY pgrst, 'reload schema';
