-- 20 XP, con el multiplicador de racha, al llegar al 90% de la meta calórica
-- del día. Una sola vez por día local. Si se borra comida y el día baja del
-- umbral, se revierte la misma cantidad que se otorgó.

CREATE TABLE IF NOT EXISTS public.food_day_xp (
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  day DATE NOT NULL,
  xp INTEGER NOT NULL CHECK (xp > 0),
  calorie_budget INTEGER NOT NULL CHECK (calorie_budget > 0),
  awarded_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, day)
);

ALTER TABLE public.food_day_xp ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users read own food day xp" ON public.food_day_xp;
CREATE POLICY "Users read own food day xp"
  ON public.food_day_xp FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

REVOKE ALL ON TABLE public.food_day_xp FROM PUBLIC, anon, authenticated;
GRANT SELECT ON TABLE public.food_day_xp TO authenticated;

CREATE OR REPLACE FUNCTION public.food_local_ts(p_at TIMESTAMPTZ, p_offset_minutes INTEGER)
RETURNS TIMESTAMP
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT (p_at AT TIME ZONE 'UTC') + make_interval(mins => p_offset_minutes);
$$;

CREATE OR REPLACE FUNCTION public.food_week_streak(p_user UUID, p_offset_minutes INTEGER)
RETURNS INTEGER
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_today DATE;
  v_week DATE;
  v_count INTEGER;
  v_streak INTEGER := 0;
BEGIN
  v_today := public.food_local_ts(now(), p_offset_minutes)::date;
  v_week := v_today - ((EXTRACT(ISODOW FROM v_today)::int) - 1);

  SELECT COUNT(DISTINCT public.food_local_ts(w.completed_at, p_offset_minutes)::date)
    INTO v_count
  FROM public.workouts w
  WHERE w.user_id = p_user
    AND w.completed_at IS NOT NULL
    AND public.food_local_ts(w.completed_at, p_offset_minutes)::date >= v_week
    AND public.food_local_ts(w.completed_at, p_offset_minutes)::date < v_week + 7;

  IF v_count >= 4 THEN
    v_streak := 1;
  END IF;
  v_week := v_week - 7;

  LOOP
    SELECT COUNT(DISTINCT public.food_local_ts(w.completed_at, p_offset_minutes)::date)
      INTO v_count
    FROM public.workouts w
    WHERE w.user_id = p_user
      AND w.completed_at IS NOT NULL
      AND public.food_local_ts(w.completed_at, p_offset_minutes)::date >= v_week
      AND public.food_local_ts(w.completed_at, p_offset_minutes)::date < v_week + 7;
    EXIT WHEN v_count < 4;
    v_streak := v_streak + 1;
    v_week := v_week - 7;
    EXIT WHEN v_streak >= 99;
  END LOOP;

  RETURN v_streak;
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

CREATE OR REPLACE FUNCTION public.sync_food_day_xp(
  p_day DATE,
  p_offset_minutes INTEGER
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user UUID := auth.uid();
  v_offset INTEGER;
  v_start TIMESTAMPTZ;
  v_end TIMESTAMPTZ;
  v_budget INTEGER;
  v_eaten INTEGER;
  v_streak INTEGER;
  v_xp INTEGER;
  v_existing public.food_day_xp%ROWTYPE;
  v_before BIGINT;
  v_after BIGINT;
BEGIN
  IF v_user IS NULL THEN
    RAISE EXCEPTION 'not authenticated';
  END IF;
  IF p_day IS NULL OR p_offset_minutes IS NULL THEN
    RAISE EXCEPTION 'day and offset are required';
  END IF;

  v_offset := GREATEST(-840, LEAST(840, p_offset_minutes));
  v_start := (p_day::timestamp - make_interval(mins => v_offset)) AT TIME ZONE 'UTC';
  v_end := ((p_day + 1)::timestamp - make_interval(mins => v_offset)) AT TIME ZONE 'UTC';

  PERFORM 1 FROM public.profiles WHERE id = v_user FOR UPDATE;

  SELECT COALESCE(SUM(GREATEST(f.calories_kcal, 0)), 0)
    INTO v_eaten
  FROM public.food_entries f
  WHERE f.user_id = v_user
    AND f.logged_at >= v_start
    AND f.logged_at < v_end;

  SELECT * INTO v_existing
  FROM public.food_day_xp
  WHERE user_id = v_user AND day = p_day;

  IF FOUND THEN
    IF v_eaten::numeric >= v_existing.calorie_budget * 0.9 THEN
      RETURN jsonb_build_object('xp_delta', 0, 'leveled_up', false);
    END IF;

    SELECT total_xp INTO v_before FROM public.profiles WHERE id = v_user FOR UPDATE;
    v_after := GREATEST(0, COALESCE(v_before, 0) - v_existing.xp);
    UPDATE public.profiles
      SET total_xp = v_after, updated_at = now()
      WHERE id = v_user;
    DELETE FROM public.food_day_xp WHERE user_id = v_user AND day = p_day;
    RETURN jsonb_build_object('xp_delta', -v_existing.xp, 'leveled_up', false);
  END IF;

  v_budget := public.food_day_calorie_budget(v_user, p_day, v_offset);
  IF v_budget <= 0 OR v_eaten::numeric < v_budget * 0.9 THEN
    RETURN jsonb_build_object('xp_delta', 0, 'leveled_up', false);
  END IF;

  v_streak := public.food_week_streak(v_user, v_offset);
  v_xp := ROUND(20 * (1 + LEAST(GREATEST(v_streak, 0), 99) * 0.01));

  SELECT total_xp INTO v_before FROM public.profiles WHERE id = v_user FOR UPDATE;
  v_after := COALESCE(v_before, 0) + v_xp;

  INSERT INTO public.food_day_xp (user_id, day, xp, calorie_budget)
  VALUES (v_user, p_day, v_xp, v_budget);

  UPDATE public.profiles
    SET total_xp = v_after, updated_at = now()
    WHERE id = v_user;

  RETURN jsonb_build_object(
    'xp_delta', v_xp,
    'leveled_up', public.food_level_from_xp(v_after) > public.food_level_from_xp(COALESCE(v_before, 0))
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.food_level_from_xp(p_xp BIGINT)
RETURNS INTEGER
LANGUAGE plpgsql
IMMUTABLE
AS $$
DECLARE
  v_level INTEGER := 1;
  v_left BIGINT := GREATEST(COALESCE(p_xp, 0), 0);
  v_cost INTEGER;
BEGIN
  WHILE v_level < 10000 LOOP
    v_cost := 90 + 10 * (((v_level - 1) / 10) + 1);
    EXIT WHEN v_left < v_cost;
    v_left := v_left - v_cost;
    v_level := v_level + 1;
  END LOOP;
  RETURN v_level;
END;
$$;

REVOKE ALL ON FUNCTION public.food_local_ts(TIMESTAMPTZ, INTEGER) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.food_week_streak(UUID, INTEGER) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.food_day_calorie_budget(UUID, DATE, INTEGER) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.food_level_from_xp(BIGINT) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.sync_food_day_xp(DATE, INTEGER) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.sync_food_day_xp(DATE, INTEGER) TO authenticated;

NOTIFY pgrst, 'reload schema';
