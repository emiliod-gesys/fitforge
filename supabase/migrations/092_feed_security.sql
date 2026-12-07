-- publish_feed_post recibe el autor como parámetro. Con permiso de ejecución
-- para anon y authenticated, cualquiera con la llave pública podía publicar a
-- nombre de otro usuario y saltarse el plan de pago de create_feed_post. Solo
-- la llaman funciones del servidor (todas SECURITY DEFINER).
REVOKE EXECUTE ON FUNCTION public.publish_feed_post(UUID, TEXT, TEXT, JSONB)
  FROM PUBLIC, anon, authenticated;

-- La metadata de una publicación puede traer rutas ajenas; a la papelera solo
-- van fotos de la carpeta de su autor.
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
  WHERE (storage.foldername(m.path))[1] = o.actor_id::text
  ON CONFLICT (object_path) DO NOTHING;
  RETURN NULL;
END;
$$;

REVOKE ALL ON FUNCTION public.queue_deleted_feed_post_media() FROM PUBLIC, anon, authenticated;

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
   AND w.user_id = p.actor_id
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
    AND (storage.foldername(m.path))[1] = n.actor_id::text
  ON CONFLICT (object_path) DO NOTHING;

  UPDATE public.workouts w
  SET finish_photo_path = NULL
  FROM public.feed_posts p
  WHERE p.created_at < v_cutoff
    AND p.type = 'workout_completed'
    AND p.metadata->>'workout_id' = w.id::text
    AND w.user_id = p.actor_id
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

  INSERT INTO public.feed_media_trash (object_path)
  SELECT o.name
  FROM storage.objects o
  WHERE o.bucket_id = 'feed-media'
    AND o.created_at < v_cutoff
    AND NOT EXISTS (
      SELECT 1
      FROM public.feed_posts p
      WHERE o.name = ANY (public.feed_media_paths(p.metadata))
    )
    AND NOT EXISTS (
      SELECT 1
      FROM public.workouts w
      WHERE w.finish_photo_path = o.name
    )
  ON CONFLICT (object_path) DO NOTHING;

  RETURN deleted_count;
END;
$$;

REVOKE ALL ON FUNCTION public.cleanup_old_social_feed_notifications() FROM PUBLIC, anon, authenticated;
