-- Un día de pierna con prensa de máquina supera 30 000 kg sin ser fraude.
-- El rechazo por volumen imposible sigue en 80 000 kg.

CREATE OR REPLACE FUNCTION public.validate_workout_row(
  p_workout_id UUID,
  p_user_id UUID,
  p_started_at TIMESTAMPTZ,
  p_completed_at TIMESTAMPTZ,
  p_duration_minutes INT,
  p_total_volume DOUBLE PRECISION,
  p_active_calories_kcal INT,
  p_runner_avg_pace_sec_per_km DOUBLE PRECISION,
  p_is_hyrox_system BOOLEAN
)
RETURNS JSONB
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_reasons TEXT[] := ARRAY[]::TEXT[];
  v_status TEXT := 'valid';
  v_duration INT;
  v_total_reps BIGINT := 0;
  v_total_distance DOUBLE PRECISION := 0;
  v_workouts_same_day INT := 0;
  v_set RECORD;
  v_pace DOUBLE PRECISION;
BEGIN
  IF p_completed_at IS NULL OR p_started_at IS NULL THEN
    RETURN jsonb_build_object('status', 'valid', 'reasons', '[]'::jsonb);
  END IF;

  v_duration := GREATEST(
    0,
    COALESCE(
      NULLIF(p_duration_minutes, 0),
      (EXTRACT(EPOCH FROM (p_completed_at - p_started_at)) / 60.0)::INT
    )
  );

  IF v_duration < 2 THEN
    v_reasons := array_append(v_reasons, 'duration_too_short');
    v_status := 'rejected';
  ELSIF v_duration > 480 THEN
    v_reasons := array_append(v_reasons, 'duration_too_long');
    v_status := 'rejected';
  ELSIF v_duration < 5
        AND COALESCE(p_total_volume, 0) > 7500
        AND NOT COALESCE(p_is_hyrox_system, FALSE) THEN
    v_reasons := array_append(v_reasons, 'duration_short_high_volume');
    IF v_status = 'valid' THEN
      v_status := 'suspicious';
    END IF;
  END IF;

  IF NOT COALESCE(p_is_hyrox_system, FALSE) THEN
    IF COALESCE(p_total_volume, 0) > 80000 THEN
      v_reasons := array_append(v_reasons, 'volume_too_high');
      v_status := 'rejected';
    ELSIF COALESCE(p_total_volume, 0) > 60000 THEN
      v_reasons := array_append(v_reasons, 'volume_high');
      IF v_status = 'valid' THEN
        v_status := 'suspicious';
      END IF;
    END IF;

    IF v_duration >= 1 THEN
      IF (COALESCE(p_total_volume, 0) / v_duration::double precision) > 2000 THEN
        v_reasons := array_append(v_reasons, 'volume_per_minute_too_high');
        v_status := 'rejected';
      ELSIF (COALESCE(p_total_volume, 0) / v_duration::double precision) > 800 THEN
        v_reasons := array_append(v_reasons, 'volume_per_minute_high');
        IF v_status = 'valid' THEN
          v_status := 'suspicious';
        END IF;
      END IF;
    END IF;
  END IF;

  SELECT
    COALESCE(SUM(ws.reps) FILTER (
      WHERE ws.completed = TRUE AND COALESCE(ws.logging_type, 'strength') = 'strength'
    ), 0)::bigint,
    COALESCE(SUM(ws.distance_meters) FILTER (
      WHERE ws.completed = TRUE
        AND ws.distance_meters IS NOT NULL
        AND ws.distance_meters > 0
    ), 0)::double precision
  INTO v_total_reps, v_total_distance
  FROM public.workout_exercises we
  JOIN public.workout_sets ws ON ws.workout_exercise_id = we.id
  WHERE we.workout_id = p_workout_id;

  IF v_total_reps > 5000 THEN
    v_reasons := array_append(v_reasons, 'total_reps_too_high');
    v_status := 'rejected';
  ELSIF v_total_reps > 2000 THEN
    v_reasons := array_append(v_reasons, 'total_reps_high');
    IF v_status = 'valid' THEN
      v_status := 'suspicious';
    END IF;
  END IF;

  IF v_total_distance > 100000 THEN
    v_reasons := array_append(v_reasons, 'distance_too_high');
    v_status := 'rejected';
  ELSIF v_total_distance > 50000 THEN
    v_reasons := array_append(v_reasons, 'distance_high');
    IF v_status = 'valid' THEN
      v_status := 'suspicious';
    END IF;
  END IF;

  IF p_active_calories_kcal IS NOT NULL THEN
    IF p_active_calories_kcal > 3000 THEN
      v_reasons := array_append(v_reasons, 'calories_too_high');
      v_status := 'rejected';
    ELSIF p_active_calories_kcal > 1800 THEN
      v_reasons := array_append(v_reasons, 'calories_high');
      IF v_status = 'valid' THEN
        v_status := 'suspicious';
      END IF;
    END IF;
  END IF;

  IF p_runner_avg_pace_sec_per_km IS NOT NULL AND p_runner_avg_pace_sec_per_km > 0 THEN
    IF p_runner_avg_pace_sec_per_km < 120 THEN
      v_reasons := array_append(v_reasons, 'runner_pace_too_fast');
      v_status := 'rejected';
    ELSIF p_runner_avg_pace_sec_per_km < 160 THEN
      v_reasons := array_append(v_reasons, 'runner_pace_fast');
      IF v_status = 'valid' THEN
        v_status := 'suspicious';
      END IF;
    END IF;
  END IF;

  FOR v_set IN
    SELECT ws.weight, ws.reps, ws.duration_seconds, ws.distance_meters, ws.logging_type
    FROM public.workout_exercises we
    JOIN public.workout_sets ws ON ws.workout_exercise_id = we.id
    WHERE we.workout_id = p_workout_id
      AND ws.completed = TRUE
  LOOP
    IF COALESCE(v_set.logging_type, 'strength') = 'strength' THEN
      IF COALESCE(v_set.reps, 0) > 300 THEN
        v_reasons := array_append(v_reasons, 'reps_per_set_too_high');
        v_status := 'rejected';
      ELSIF COALESCE(v_set.reps, 0) > 100 THEN
        v_reasons := array_append(v_reasons, 'reps_per_set_high');
        IF v_status = 'valid' THEN
          v_status := 'suspicious';
        END IF;
      END IF;
    END IF;

    IF v_set.weight IS NOT NULL AND v_set.weight > 0 THEN
      IF v_set.weight > 500 THEN
        v_reasons := array_append(v_reasons, 'weight_too_high');
        v_status := 'rejected';
      ELSIF v_set.weight > 350 THEN
        v_reasons := array_append(v_reasons, 'weight_high');
        IF v_status = 'valid' THEN
          v_status := 'suspicious';
        END IF;
      END IF;
    END IF;

    IF v_set.distance_meters IS NOT NULL
       AND v_set.distance_meters > 0
       AND v_set.duration_seconds IS NOT NULL
       AND v_set.duration_seconds > 0 THEN
      v_pace := v_set.duration_seconds::double precision / (v_set.distance_meters / 1000.0);
      IF v_pace < 120 THEN
        v_reasons := array_append(v_reasons, 'pace_too_fast');
        v_status := 'rejected';
      ELSIF v_pace < 160 THEN
        v_reasons := array_append(v_reasons, 'pace_fast');
        IF v_status = 'valid' THEN
          v_status := 'suspicious';
        END IF;
      END IF;
    END IF;
  END LOOP;

  SELECT COUNT(*)::INT INTO v_workouts_same_day
  FROM public.workouts w
  WHERE w.user_id = p_user_id
    AND w.completed_at IS NOT NULL
    AND w.id <> p_workout_id
    AND (w.completed_at AT TIME ZONE 'UTC')::date = (p_completed_at AT TIME ZONE 'UTC')::date;

  IF v_workouts_same_day >= 8 THEN
    v_reasons := array_append(v_reasons, 'too_many_workouts_same_day');
    v_status := 'rejected';
  ELSIF v_workouts_same_day >= 5 THEN
    v_reasons := array_append(v_reasons, 'many_workouts_same_day');
    IF v_status = 'valid' THEN
      v_status := 'suspicious';
    END IF;
  END IF;

  RETURN jsonb_build_object(
    'status', v_status,
    'reasons', to_jsonb(v_reasons)
  );
END;
$$;

-- Sesiones ya marcadas solo por volume_high que quedan debajo del nuevo límite.
UPDATE public.workouts
SET validation_status = 'valid',
    validation_reasons = '[]'::jsonb
WHERE validation_status = 'suspicious'
  AND validation_reasons = '["volume_high"]'::jsonb
  AND COALESCE(total_volume, 0) <= 60000;
