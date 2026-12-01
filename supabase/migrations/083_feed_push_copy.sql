-- El push del feed se dispara al insertar la fila. Antes el mensaje de un
-- entreno era solo el nombre de la rutina y el título fijo "FORGEN"; el nombre
-- de quien entrenó se escribía después, cuando el aviso ya había salido.

CREATE OR REPLACE FUNCTION public.social_workout_friend_message(
  p_actor_name TEXT,
  p_workout_name TEXT,
  p_duration_minutes INT,
  p_exercise_count INT,
  p_calories INT
)
RETURNS TEXT
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT concat_ws(
    ' · ',
    p_actor_name || ' completó "' || replace(
      coalesce(nullif(btrim(p_workout_name), ''), 'un entreno'),
      '"',
      ''
    ) || '"',
    CASE
      WHEN coalesce(p_duration_minutes, 0) >= 60 THEN
        (p_duration_minutes / 60)::text || ' h' ||
        CASE
          WHEN p_duration_minutes % 60 > 0
            THEN ' ' || (p_duration_minutes % 60)::text || ' min'
          ELSE ''
        END
      WHEN coalesce(p_duration_minutes, 0) > 0
        THEN p_duration_minutes::text || ' min'
      ELSE NULL
    END,
    CASE
      WHEN coalesce(p_exercise_count, 0) = 1 THEN '1 ejercicio'
      WHEN coalesce(p_exercise_count, 0) > 1
        THEN p_exercise_count::text || ' ejercicios'
      ELSE NULL
    END,
    CASE
      WHEN coalesce(p_calories, 0) > 0 THEN p_calories::text || ' kcal'
      ELSE NULL
    END
  );
$$;

REVOKE ALL ON FUNCTION public.social_workout_friend_message(TEXT, TEXT, INT, INT, INT) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.social_workout_friend_message(TEXT, TEXT, INT, INT, INT) FROM anon, authenticated;

CREATE OR REPLACE FUNCTION public.publish_feed_post(
  p_actor_id UUID,
  p_type TEXT,
  p_message TEXT,
  p_metadata JSONB DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_post_id UUID;
  v_meta JSONB;
  v_friend_message TEXT;
  friend_id UUID;
BEGIN
  v_meta := coalesce(p_metadata, '{}'::jsonb);
  v_friend_message := nullif(btrim(coalesce(v_meta->>'friend_message', '')), '');
  v_meta := v_meta - 'friend_message';

  INSERT INTO public.feed_posts (actor_id, type, message, metadata)
  VALUES (p_actor_id, p_type, p_message, v_meta)
  RETURNING id INTO v_post_id;

  v_meta := v_meta || jsonb_build_object('post_id', v_post_id);

  INSERT INTO public.social_notifications (user_id, actor_id, type, message, metadata)
  VALUES (p_actor_id, p_actor_id, p_type, p_message, v_meta);

  FOR friend_id IN
    SELECT CASE
      WHEN f.requester_id = p_actor_id THEN f.addressee_id
      ELSE f.requester_id
    END
    FROM public.friendships f
    WHERE f.status = 'accepted'
      AND (f.requester_id = p_actor_id OR f.addressee_id = p_actor_id)
  LOOP
    IF public.is_friend_muted(friend_id, p_actor_id) THEN
      CONTINUE;
    END IF;

    INSERT INTO public.social_notifications (user_id, actor_id, type, message, metadata)
    VALUES (
      friend_id,
      p_actor_id,
      p_type,
      coalesce(v_friend_message, p_message),
      v_meta
    );
  END LOOP;

  RETURN v_post_id;
END;
$$;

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
  actor_id UUID;
  trimmed TEXT;
  meta JSONB;
  pr_exercise_id TEXT;
  pr_record_type TEXT;
  actor_name TEXT;
  friend_message TEXT;
BEGIN
  actor_id := auth.uid();
  IF actor_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  trimmed := left(trim(coalesce(p_text, '')), 150);
  meta := coalesce(p_metadata, '{}'::jsonb);

  IF char_length(trim(coalesce(p_text, ''))) > 150 THEN
    RAISE EXCEPTION 'Post text exceeds 150 characters';
  END IF;

  IF trimmed = ''
     AND coalesce(meta->>'image_path', '') = ''
     AND meta->'pr' IS NULL THEN
    RAISE EXCEPTION 'Post must include text, image, or a personal record';
  END IF;

  IF meta ? 'pr' THEN
    pr_exercise_id := meta->'pr'->>'exercise_id';
    pr_record_type := coalesce(meta->'pr'->>'record_type', 'strength');
    IF pr_exercise_id IS NULL OR char_length(pr_exercise_id) = 0 THEN
      RAISE EXCEPTION 'Invalid personal record metadata';
    END IF;

    IF NOT EXISTS (
      SELECT 1
      FROM public.personal_records pr
      WHERE pr.user_id = actor_id
        AND pr.exercise_id = pr_exercise_id
        AND pr.record_type = pr_record_type
    ) THEN
      RAISE EXCEPTION 'Personal record not found';
    END IF;
  END IF;

  IF coalesce(meta->>'image_path', '') <> ''
     AND (storage.foldername(meta->>'image_path'))[1] <> actor_id::text THEN
    RAISE EXCEPTION 'Invalid image path';
  END IF;

  actor_name := public.social_actor_display_name(actor_id);
  IF trimmed <> '' THEN
    friend_message := actor_name || ' publicó: ' || trimmed;
  ELSIF meta ? 'pr' THEN
    friend_message := actor_name || ' publicó un récord en ' || coalesce(
      nullif(btrim(meta->'pr'->>'exercise_name'), ''),
      'un ejercicio'
    );
  ELSE
    friend_message := actor_name || ' publicó una foto';
  END IF;

  meta := meta || jsonb_build_object('text', trimmed, 'friend_message', friend_message);

  PERFORM public.publish_feed_post(actor_id, 'user_post', trimmed, meta);
END;
$$;

CREATE OR REPLACE FUNCTION public.notify_friends_feed_event(
  p_type TEXT,
  p_message TEXT,
  p_metadata JSONB DEFAULT NULL
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  actor_id UUID;
  actor_name TEXT;
  meta JSONB;
  friend_message TEXT;
  tier_n INT;
  tier_name TEXT;
  category_name TEXT;
BEGIN
  actor_id := auth.uid();
  IF actor_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  IF p_type NOT IN ('milestone_unlocked', 'level_up', 'pr_unlocked') THEN
    RAISE EXCEPTION 'Invalid feed event type';
  END IF;

  actor_name := public.social_actor_display_name(actor_id);
  meta := coalesce(p_metadata, '{}'::jsonb);

  IF p_type = 'level_up' THEN
    friend_message := actor_name || ' subió al nivel ' || coalesce(nullif(meta->>'level', ''), '?');
  ELSIF p_type = 'pr_unlocked' THEN
    friend_message := actor_name || ' batió un récord en ' || coalesce(
      nullif(btrim(meta->>'exercise_name'), ''),
      'un ejercicio'
    );
  ELSE
    tier_n := CASE
      WHEN coalesce(meta->>'tier', '') ~ '^[0-9]+$' THEN (meta->>'tier')::int
      ELSE 1
    END;
    tier_name := CASE least(greatest(tier_n, 1), 8)
      WHEN 1 THEN 'Bronce'
      WHEN 2 THEN 'Plata'
      WHEN 3 THEN 'Oro'
      WHEN 4 THEN 'Platino'
      WHEN 5 THEN 'Diamante'
      WHEN 6 THEN 'Maestro'
      WHEN 7 THEN 'Gran maestro'
      ELSE 'Leyenda'
    END;
    category_name := CASE meta->>'category'
      WHEN 'reps' THEN 'repeticiones'
      WHEN 'volume' THEN 'volumen'
      WHEN 'distance' THEN 'distancia'
      WHEN 'calories' THEN 'calorías'
      WHEN 'workouts' THEN 'entrenos'
      ELSE 'progreso'
    END;
    friend_message := actor_name || ' desbloqueó la medalla ' || tier_name || ' de ' || category_name;
  END IF;

  meta := meta || jsonb_build_object('friend_message', friend_message);

  PERFORM public.publish_feed_post(actor_id, p_type, p_message, meta);
END;
$$;

CREATE OR REPLACE FUNCTION public.notify_friends_workout_complete()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  actor_name TEXT;
  exercise_count INT;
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

  friend_message := public.social_workout_friend_message(
    actor_name,
    NEW.name,
    NEW.duration_minutes,
    exercise_count,
    NEW.active_calories_kcal
  );

  PERFORM public.publish_feed_post(
    NEW.user_id,
    'workout_completed',
    NEW.name,
    jsonb_build_object(
      'workout_name', NEW.name,
      'workout_id', NEW.id,
      'friend_message', friend_message
    )
  );

  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.notify_social_push()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  webhook_secret text;
  request_id bigint;
BEGIN
  IF NEW.user_id = NEW.actor_id
     AND NEW.type IN (
       'workout_completed',
       'milestone_unlocked',
       'level_up',
       'pr_unlocked',
       'user_post'
     ) THEN
    RETURN NEW;
  END IF;

  SELECT decrypted_secret INTO webhook_secret
  FROM vault.decrypted_secrets
  WHERE name = 'social_push_webhook_secret'
  LIMIT 1;

  IF webhook_secret IS NULL OR length(webhook_secret) = 0 THEN
    RETURN NEW;
  END IF;

  SELECT net.http_post(
    url := 'https://cpxpqklbmiwguvuwifpd.supabase.co/functions/v1/send-social-push',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer ' || webhook_secret
    ),
    body := jsonb_build_object(
      'type', 'INSERT',
      'table', 'social_notifications',
      'record', jsonb_build_object(
        'user_id', NEW.user_id,
        'actor_id', NEW.actor_id,
        'actor_name', public.social_actor_display_name(NEW.actor_id),
        'message', NEW.message,
        'type', NEW.type
      )
    )
  ) INTO request_id;

  RETURN NEW;
END;
$$;
