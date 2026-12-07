-- Feed premium. Solo los planes de pago publican a mano: texto de hasta 500
-- caracteres, hasta 4 fotos, una rutina o un récord. La tarjeta automática de
-- cada entreno lleva sus números y la silueta del recorrido, sin coordenadas.
--
-- Supabase ya no deja borrar archivos de Storage con SQL, y por eso la limpieza
-- horaria fallaba y borrar una publicación con foto daba error. Ahora las fotos
-- se encolan en feed_media_trash y la función feed-media-cleanup las borra con
-- la API de Storage.

CREATE OR REPLACE FUNCTION public.feed_media_paths(p_metadata JSONB)
RETURNS TEXT[]
LANGUAGE sql
IMMUTABLE
SET search_path = public
AS $$
  SELECT coalesce(array_agg(path ORDER BY first_ord), ARRAY[]::TEXT[])
  FROM (
    SELECT path, min(ord) AS first_ord
    FROM (
      SELECT p_metadata->>'image_path' AS path, 0::BIGINT AS ord
      UNION ALL
      SELECT e.path, e.ord
      FROM jsonb_array_elements_text(
        CASE
          WHEN jsonb_typeof(p_metadata->'image_paths') = 'array'
            THEN p_metadata->'image_paths'
          ELSE '[]'::jsonb
        END
      ) WITH ORDINALITY AS e(path, ord)
    ) raw
    WHERE coalesce(btrim(path), '') <> ''
    GROUP BY path
  ) deduped;
$$;

REVOKE ALL ON FUNCTION public.feed_media_paths(JSONB) FROM PUBLIC, anon, authenticated;

CREATE TABLE IF NOT EXISTS public.feed_media_trash (
  object_path TEXT PRIMARY KEY,
  queued_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.feed_media_trash ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.feed_media_trash FROM anon, authenticated;
GRANT SELECT, INSERT, DELETE ON public.feed_media_trash TO service_role;

-- Cubre también el borrado en cascada al eliminar una cuenta.
CREATE OR REPLACE FUNCTION public.queue_deleted_feed_post_media()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.feed_media_trash (object_path)
  SELECT DISTINCT m.path
  FROM old_rows o
  CROSS JOIN LATERAL unnest(public.feed_media_paths(o.metadata)) AS m(path)
  ON CONFLICT (object_path) DO NOTHING;
  RETURN NULL;
END;
$$;

REVOKE ALL ON FUNCTION public.queue_deleted_feed_post_media() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS feed_posts_queue_media_after_delete ON public.feed_posts;
CREATE TRIGGER feed_posts_queue_media_after_delete
  AFTER DELETE ON public.feed_posts
  REFERENCING OLD TABLE AS old_rows
  FOR EACH STATEMENT
  EXECUTE FUNCTION public.queue_deleted_feed_post_media();

CREATE OR REPLACE FUNCTION public.cleanup_old_social_feed_notifications()
RETURNS INTEGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_cutoff TIMESTAMPTZ := NOW() - INTERVAL '7 days';
  deleted_count INTEGER;
BEGIN
  INSERT INTO public.feed_media_trash (object_path)
  SELECT w.finish_photo_path
  FROM public.feed_posts p
  JOIN public.workouts w
    ON p.metadata->>'workout_id' = w.id::text
  WHERE p.type = 'workout_completed'
    AND p.created_at < v_cutoff
    AND coalesce(w.finish_photo_path, '') <> ''
  UNION
  SELECT m.path
  FROM public.social_notifications n
  CROSS JOIN LATERAL unnest(public.feed_media_paths(n.metadata)) AS m(path)
  WHERE n.type IN (
      'workout_completed',
      'milestone_unlocked',
      'level_up',
      'pr_unlocked',
      'user_post'
    )
    AND n.created_at < v_cutoff
  ON CONFLICT (object_path) DO NOTHING;

  UPDATE public.workouts w
  SET finish_photo_path = NULL
  FROM public.feed_posts p
  WHERE p.created_at < v_cutoff
    AND p.type = 'workout_completed'
    AND p.metadata->>'workout_id' = w.id::text
    AND w.finish_photo_path IS NOT NULL;

  DELETE FROM public.feed_posts
  WHERE created_at < v_cutoff;

  DELETE FROM public.social_notifications
  WHERE type IN (
      'workout_completed',
      'milestone_unlocked',
      'level_up',
      'pr_unlocked',
      'user_post'
    )
    AND created_at < v_cutoff;

  GET DIAGNOSTICS deleted_count = ROW_COUNT;
  RETURN deleted_count;
END;
$$;

REVOKE ALL ON FUNCTION public.cleanup_old_social_feed_notifications() FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.delete_feed_post(p_post_id UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_actor UUID := auth.uid();
  post_actor_id UUID;
  post_metadata JSONB;
  v_paths TEXT[];
  v_workout_id TEXT;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  SELECT p.actor_id, p.metadata
  INTO post_actor_id, post_metadata
  FROM public.feed_posts p
  WHERE p.id = p_post_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Post not found';
  END IF;

  IF post_actor_id IS DISTINCT FROM v_actor THEN
    RAISE EXCEPTION 'Not allowed';
  END IF;

  v_paths := public.feed_media_paths(post_metadata);
  v_workout_id := nullif(post_metadata->>'workout_id', '');

  INSERT INTO public.feed_media_trash (object_path)
  SELECT w.finish_photo_path
  FROM public.workouts w
  WHERE w.user_id = v_actor
    AND coalesce(w.finish_photo_path, '') <> ''
    AND (w.finish_photo_path = ANY (v_paths) OR w.id::text = v_workout_id)
  ON CONFLICT (object_path) DO NOTHING;

  UPDATE public.workouts w
  SET finish_photo_path = NULL
  WHERE w.user_id = v_actor
    AND w.finish_photo_path IS NOT NULL
    AND (w.finish_photo_path = ANY (v_paths) OR w.id::text = v_workout_id);

  DELETE FROM public.social_notifications
  WHERE metadata->>'post_id' = p_post_id::text;

  DELETE FROM public.feed_posts
  WHERE id = p_post_id
    AND actor_id = v_actor;
END;
$$;

REVOKE ALL ON FUNCTION public.delete_feed_post(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.delete_feed_post(UUID) TO authenticated;

CREATE OR REPLACE FUNCTION public.create_feed_post(
  p_text TEXT,
  p_metadata JSONB DEFAULT '{}'::jsonb
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_actor UUID := auth.uid();
  v_tier TEXT;
  v_source TEXT;
  v_expires TIMESTAMPTZ;
  v_text TEXT;
  v_input JSONB;
  v_meta JSONB;
  v_paths TEXT[];
  v_path TEXT;
  v_photo_count INT;
  v_routine_id UUID;
  v_routine JSONB;
  v_pr_exercise_id TEXT;
  v_pr_record_type TEXT;
  v_actor_name TEXT;
  v_friend_message TEXT;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  SELECT coalesce(subscription_tier, 'free'), subscription_source, subscription_expires_at
  INTO v_tier, v_source, v_expires
  FROM public.profiles
  WHERE id = v_actor;

  IF v_source = 'courtesy' AND v_expires IS NOT NULL AND v_expires <= NOW() THEN
    v_tier := 'free';
  END IF;

  IF coalesce(v_tier, 'free') = 'free' THEN
    RAISE EXCEPTION 'feed_post_requires_plan';
  END IF;

  v_text := btrim(coalesce(p_text, ''));
  IF char_length(v_text) > 500 THEN
    RAISE EXCEPTION 'Post text exceeds 500 characters';
  END IF;

  v_input := coalesce(p_metadata, '{}'::jsonb);

  v_paths := public.feed_media_paths(v_input);
  v_photo_count := coalesce(array_length(v_paths, 1), 0);
  IF v_photo_count > 4 THEN
    RAISE EXCEPTION 'Too many images';
  END IF;

  FOREACH v_path IN ARRAY v_paths LOOP
    IF (storage.foldername(v_path))[1] IS DISTINCT FROM v_actor::text THEN
      RAISE EXCEPTION 'Invalid image path';
    END IF;
  END LOOP;

  IF coalesce(v_input->>'routine_id', '') <> '' THEN
    BEGIN
      v_routine_id := (v_input->>'routine_id')::uuid;
    EXCEPTION WHEN invalid_text_representation THEN
      RAISE EXCEPTION 'Routine not found';
    END;

    SELECT jsonb_build_object(
      'id', r.id,
      'name', r.name,
      'description', r.description,
      'target_muscles', coalesce(to_jsonb(r.target_muscles), '[]'::jsonb),
      'exercises', coalesce((
        SELECT jsonb_agg(to_jsonb(re) - 'routine_id' ORDER BY re.order_index, re.id)
        FROM (
          SELECT *
          FROM public.routine_exercises x
          WHERE x.routine_id = r.id
          ORDER BY x.order_index, x.id
          LIMIT 40
        ) re
      ), '[]'::jsonb)
    )
    INTO v_routine
    FROM public.routines r
    WHERE r.id = v_routine_id
      AND r.user_id = v_actor;

    IF v_routine IS NULL THEN
      RAISE EXCEPTION 'Routine not found';
    END IF;
  END IF;

  IF v_input ? 'pr' THEN
    v_pr_exercise_id := v_input->'pr'->>'exercise_id';
    v_pr_record_type := coalesce(v_input->'pr'->>'record_type', 'strength');
    IF coalesce(v_pr_exercise_id, '') = '' THEN
      RAISE EXCEPTION 'Invalid personal record metadata';
    END IF;

    IF NOT EXISTS (
      SELECT 1
      FROM public.personal_records pr
      WHERE pr.user_id = v_actor
        AND pr.exercise_id = v_pr_exercise_id
        AND pr.record_type = v_pr_record_type
    ) THEN
      RAISE EXCEPTION 'Personal record not found';
    END IF;
  END IF;

  IF v_text = '' AND v_photo_count = 0 AND v_routine IS NULL AND NOT (v_input ? 'pr') THEN
    RAISE EXCEPTION 'Post must include text, image, routine, or a personal record';
  END IF;

  v_meta := jsonb_build_object('text', v_text);
  IF v_photo_count > 0 THEN
    v_meta := v_meta || jsonb_build_object(
      'image_path', v_paths[1],
      'image_paths', to_jsonb(v_paths)
    );
  END IF;
  IF v_routine IS NOT NULL THEN
    v_meta := v_meta || jsonb_build_object('routine', v_routine);
  END IF;
  IF v_input ? 'pr' THEN
    v_meta := v_meta || jsonb_build_object('pr', v_input->'pr');
  END IF;

  v_actor_name := public.social_actor_display_name(v_actor);
  v_friend_message := CASE
    WHEN v_text <> '' THEN
      v_actor_name || ' publicó: ' || left(v_text, 140) ||
      CASE WHEN char_length(v_text) > 140 THEN '…' ELSE '' END
    WHEN v_routine IS NOT NULL THEN
      v_actor_name || ' compartió la rutina «' || coalesce(nullif(btrim(v_routine->>'name'), ''), 'sin nombre') || '»'
    WHEN v_input ? 'pr' THEN
      v_actor_name || ' publicó un récord en ' || coalesce(
        nullif(btrim(v_input->'pr'->>'exercise_name'), ''),
        'un ejercicio'
      )
    WHEN v_photo_count > 1 THEN
      v_actor_name || ' publicó ' || v_photo_count::text || ' fotos'
    ELSE
      v_actor_name || ' publicó una foto'
  END;

  PERFORM public.publish_feed_post(
    v_actor,
    'user_post',
    v_text,
    v_meta || jsonb_build_object('friend_message', v_friend_message)
  );
END;
$$;

REVOKE ALL ON FUNCTION public.create_feed_post(TEXT, JSONB) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_feed_post(TEXT, JSONB) TO authenticated;

-- Silueta del recorrido en una caja de 0 a 1000 con el norte arriba. Sin
-- coordenadas ni escala: los amigos ven la forma, no el lugar.
CREATE OR REPLACE FUNCTION public.feed_route_shape(
  p_route JSONB,
  p_max_points INT DEFAULT 64
)
RETURNS JSONB
LANGUAGE sql
IMMUTABLE
SET search_path = public
AS $$
  WITH pts AS (
    SELECT
      row_number() OVER (ORDER BY t.ord) AS n,
      (t.e->>'lat')::float8 AS lat,
      (t.e->>'lng')::float8 AS lng
    FROM jsonb_array_elements(
      CASE WHEN jsonb_typeof(p_route) = 'array' THEN p_route ELSE '[]'::jsonb END
    ) WITH ORDINALITY AS t(e, ord)
    WHERE jsonb_typeof(t.e->'lat') = 'number'
      AND jsonb_typeof(t.e->'lng') = 'number'
  ),
  stats AS (
    SELECT count(*) AS total, avg(lat) AS mean_lat
    FROM pts
  ),
  sampled AS (
    SELECT p.n, p.lng * cos(radians(s.mean_lat)) AS x, -p.lat AS y
    FROM pts p
    CROSS JOIN stats s
    WHERE s.total >= 2
      AND (
        (p.n - 1) % greatest(1, ceil(s.total::numeric / greatest(p_max_points, 2))::int) = 0
        OR p.n = s.total
      )
  ),
  box AS (
    SELECT
      min(x) AS min_x,
      min(y) AS min_y,
      greatest(max(x) - min(x), max(y) - min(y)) AS span
    FROM sampled
  )
  SELECT CASE
    WHEN (SELECT count(*) FROM sampled) < 2 OR coalesce((SELECT span FROM box), 0) <= 0 THEN NULL
    ELSE (
      SELECT jsonb_agg(
        jsonb_build_array(
          round((s.x - b.min_x) / b.span * 1000)::int,
          round((s.y - b.min_y) / b.span * 1000)::int
        )
        ORDER BY s.n
      )
      FROM sampled s
      CROSS JOIN box b
    )
  END;
$$;

REVOKE ALL ON FUNCTION public.feed_route_shape(JSONB, INT) FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.notify_friends_workout_complete()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  actor_name TEXT;
  exercise_count INT;
  set_count INT;
  distance_m NUMERIC;
  v_mode TEXT;
  v_shape JSONB;
  v_meta JSONB;
  friend_message TEXT;
BEGIN
  IF OLD.completed_at IS NOT NULL OR NEW.completed_at IS NULL THEN
    RETURN NEW;
  END IF;

  actor_name := public.social_actor_display_name(NEW.user_id);

  SELECT count(*)::int
  INTO exercise_count
  FROM public.workout_exercises
  WHERE workout_id = NEW.id;

  SELECT
    count(*) FILTER (WHERE ws.completed AND coalesce(ws.set_type, 'normal') <> 'warmup')::int,
    coalesce(sum(ws.distance_meters) FILTER (WHERE ws.completed), 0)
  INTO set_count, distance_m
  FROM public.workout_sets ws
  JOIN public.workout_exercises we ON we.id = ws.workout_exercise_id
  WHERE we.workout_id = NEW.id;

  SELECT CASE
    WHEN r.is_hyrox_system THEN 'hyrox'
    WHEN r.is_runner_system THEN 'runner'
  END
  INTO v_mode
  FROM public.routines r
  WHERE r.id = NEW.routine_id;

  v_shape := public.feed_route_shape(NEW.runner_route);
  v_mode := coalesce(
    v_mode,
    CASE
      WHEN v_shape IS NOT NULL OR NEW.runner_avg_pace_sec_per_km IS NOT NULL THEN 'runner'
      ELSE 'gym'
    END
  );

  friend_message := public.social_workout_friend_message(
    actor_name,
    NEW.name,
    NEW.duration_minutes,
    exercise_count,
    NEW.active_calories_kcal
  );

  v_meta := jsonb_build_object(
    'workout_name', NEW.name,
    'workout_id', NEW.id,
    'friend_message', friend_message,
    'mode', v_mode,
    'exercise_count', exercise_count,
    'set_count', set_count
  );
  IF coalesce(NEW.duration_minutes, 0) > 0 THEN
    v_meta := v_meta || jsonb_build_object('duration_minutes', NEW.duration_minutes);
  END IF;
  IF coalesce(NEW.total_volume, 0) > 0 THEN
    v_meta := v_meta || jsonb_build_object('volume_kg', round(NEW.total_volume));
  END IF;
  IF coalesce(NEW.active_calories_kcal, 0) > 0 THEN
    v_meta := v_meta || jsonb_build_object('calories', NEW.active_calories_kcal);
  END IF;
  IF distance_m > 0 THEN
    v_meta := v_meta || jsonb_build_object('distance_m', round(distance_m));
  END IF;
  IF coalesce(NEW.runner_avg_pace_sec_per_km, 0) > 0 THEN
    v_meta := v_meta || jsonb_build_object(
      'pace_sec_per_km',
      round(NEW.runner_avg_pace_sec_per_km::numeric)
    );
  END IF;
  IF v_shape IS NOT NULL THEN
    v_meta := v_meta || jsonb_build_object('route_shape', v_shape);
  END IF;

  PERFORM public.publish_feed_post(NEW.user_id, 'workout_completed', NEW.name, v_meta);

  RETURN NEW;
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM vault.secrets WHERE name = 'feed_media_cleanup_secret') THEN
    PERFORM vault.create_secret(
      encode(extensions.gen_random_bytes(32), 'hex'),
      'feed_media_cleanup_secret',
      'Auth for the feed-media-cleanup edge function'
    );
  END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public.check_feed_media_cleanup_token(p_token TEXT)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT coalesce(p_token, '') <> '' AND EXISTS (
    SELECT 1
    FROM vault.decrypted_secrets
    WHERE name = 'feed_media_cleanup_secret'
      AND decrypted_secret = p_token
  );
$$;

REVOKE ALL ON FUNCTION public.check_feed_media_cleanup_token(TEXT) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.check_feed_media_cleanup_token(TEXT) TO service_role;

CREATE OR REPLACE FUNCTION public.request_feed_media_cleanup()
RETURNS BIGINT
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_secret TEXT;
  v_request_id BIGINT;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.feed_media_trash) THEN
    RETURN NULL;
  END IF;

  SELECT decrypted_secret INTO v_secret
  FROM vault.decrypted_secrets
  WHERE name = 'feed_media_cleanup_secret'
  LIMIT 1;

  IF coalesce(v_secret, '') = '' THEN
    RETURN NULL;
  END IF;

  SELECT net.http_post(
    url := 'https://cpxpqklbmiwguvuwifpd.supabase.co/functions/v1/feed-media-cleanup',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer ' || v_secret
    ),
    body := '{}'::jsonb,
    timeout_milliseconds := 30000
  ) INTO v_request_id;

  RETURN v_request_id;
END;
$$;

REVOKE ALL ON FUNCTION public.request_feed_media_cleanup() FROM PUBLIC, anon, authenticated;

SELECT cron.schedule(
  'feed_media_cleanup',
  '25 * * * *',
  'SELECT public.request_feed_media_cleanup();'
);
