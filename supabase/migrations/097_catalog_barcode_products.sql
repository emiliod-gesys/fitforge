-- Alta de productos por código de barras. Las fotos no se guardan:
-- el cliente las usa solo para leer la tabla y el nombre, y aquí se
-- vuelven a comprobar el nombre, el lenguaje y los macros.

CREATE UNIQUE INDEX IF NOT EXISTS catalog_foods_barcode_unique
  ON public.catalog_foods (barcode)
  WHERE barcode IS NOT NULL;

CREATE TABLE IF NOT EXISTS public.catalog_food_registrations (
  barcode TEXT PRIMARY KEY,
  created_by UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.catalog_food_registrations ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON public.catalog_food_registrations FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.product_name_is_obscene(p_text TEXT)
RETURNS BOOLEAN
LANGUAGE plpgsql
IMMUTABLE
SET search_path = public
AS $$
DECLARE
  padded TEXT;
  word TEXT;
  words TEXT[] := ARRAY[
    'puta','puto','putos','putas','mierda','joder','cono','cabron','cabrona',
    'cabrones','maricon','marica','maricas','pendejo','pendeja','pendejos',
    'verga','vergas','pene','penes','vagina','culero','culera','chingar',
    'chingada','chingado','hijueputa','malparido','malparida','gonorrea',
    'weon','weona','huevon','huevona','pelotudo','pelotuda','fuck','shit',
    'bitch','asshole','cunt','dick','pussy','nigger','nigga','faggot','fag',
    'whore','slut'
  ];
  phrases TEXT[] := ARRAY['hijo de puta','hijo de perra'];
  phrase TEXT;
BEGIN
  padded := ' ' || trim(regexp_replace(
    public.normalize_food_search(coalesce(p_text, '')),
    '[^a-z0-9]+',
    ' ',
    'g'
  )) || ' ';
  FOREACH phrase IN ARRAY phrases LOOP
    IF position(' ' || phrase || ' ' IN padded) > 0 THEN
      RETURN TRUE;
    END IF;
  END LOOP;
  FOREACH word IN ARRAY words LOOP
    IF position(' ' || word || ' ' IN padded) > 0 THEN
      RETURN TRUE;
    END IF;
  END LOOP;
  RETURN FALSE;
END;
$$;

CREATE OR REPLACE FUNCTION public.product_names_match(p_user TEXT, p_label TEXT)
RETURNS BOOLEAN
LANGUAGE plpgsql
IMMUTABLE
SET search_path = public
AS $$
DECLARE
  a TEXT;
  b TEXT;
  stop TEXT[] := ARRAY[
    'de','del','la','las','los','el','y','con','en','para','un','una',
    'the','and','of','with'
  ];
  user_tokens TEXT[];
  label_tokens TEXT[];
  shared INT;
  denom INT;
BEGIN
  a := trim(regexp_replace(public.normalize_food_search(coalesce(p_user, '')), '[^a-z0-9]+', ' ', 'g'));
  b := trim(regexp_replace(public.normalize_food_search(coalesce(p_label, '')), '[^a-z0-9]+', ' ', 'g'));
  IF a = '' OR b = '' THEN
    RETURN FALSE;
  END IF;
  IF a = b THEN
    RETURN TRUE;
  END IF;
  IF char_length(a) >= 4 AND position(a IN b) > 0 THEN
    RETURN TRUE;
  END IF;
  IF char_length(b) >= 4 AND position(b IN a) > 0 THEN
    RETURN TRUE;
  END IF;

  SELECT coalesce(array_agg(word), ARRAY[]::TEXT[])
  INTO user_tokens
  FROM (
    SELECT word
    FROM regexp_split_to_table(a, ' ') AS word
    WHERE char_length(word) >= 3
      AND NOT (word = ANY (stop))
  ) tokens;

  SELECT coalesce(array_agg(word), ARRAY[]::TEXT[])
  INTO label_tokens
  FROM (
    SELECT word
    FROM regexp_split_to_table(b, ' ') AS word
    WHERE char_length(word) >= 3
      AND NOT (word = ANY (stop))
  ) tokens;

  IF coalesce(cardinality(user_tokens), 0) = 0
     OR coalesce(cardinality(label_tokens), 0) = 0 THEN
    RETURN FALSE;
  END IF;

  SELECT count(*)::INT
  INTO shared
  FROM unnest(user_tokens) AS token
  WHERE token = ANY (label_tokens);

  denom := least(cardinality(user_tokens), cardinality(label_tokens));
  RETURN shared >= 1 AND shared::NUMERIC / denom >= 0.5;
END;
$$;

CREATE OR REPLACE FUNCTION public.register_catalog_barcode_product(
  p_barcode TEXT,
  p_name TEXT,
  p_label_name TEXT,
  p_brand TEXT,
  p_calories NUMERIC,
  p_protein NUMERIC,
  p_carbs NUMERIC,
  p_fat NUMERIC,
  p_fiber NUMERIC,
  p_unit TEXT,
  p_serving_amount NUMERIC,
  p_serving_label TEXT
)
RETURNS SETOF public.catalog_foods
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_actor UUID := auth.uid();
  v_tier TEXT;
  v_source TEXT;
  v_expires TIMESTAMPTZ;
  v_barcode TEXT;
  v_name TEXT;
  v_label TEXT;
  v_brand TEXT;
  v_unit TEXT;
  v_id TEXT;
  v_recent INT;
  v_existing public.catalog_foods;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'barcode_product_requires_plan';
  END IF;

  SELECT coalesce(subscription_tier, 'free'), subscription_source, subscription_expires_at
  INTO v_tier, v_source, v_expires
  FROM public.profiles
  WHERE id = v_actor;

  IF v_source = 'courtesy' AND v_expires IS NOT NULL AND v_expires <= NOW() THEN
    v_tier := 'free';
  END IF;
  IF coalesce(v_tier, 'free') = 'free' THEN
    RAISE EXCEPTION 'barcode_product_requires_plan';
  END IF;

  v_barcode := regexp_replace(coalesce(p_barcode, ''), '\D', '', 'g');
  IF char_length(v_barcode) = 12 THEN
    v_barcode := '0' || v_barcode;
  END IF;
  IF char_length(v_barcode) < 8 OR char_length(v_barcode) > 14 THEN
    RAISE EXCEPTION 'barcode_product_invalid';
  END IF;

  v_name := btrim(coalesce(p_name, ''));
  v_label := btrim(coalesce(p_label_name, ''));
  IF char_length(v_name) < 2 OR char_length(v_name) > 80
     OR char_length(v_label) < 2 OR char_length(v_label) > 120 THEN
    RAISE EXCEPTION 'barcode_product_invalid';
  END IF;
  IF public.product_name_is_obscene(v_name)
     OR public.product_name_is_obscene(v_label) THEN
    RAISE EXCEPTION 'barcode_product_obscene';
  END IF;
  IF NOT public.product_names_match(v_name, v_label) THEN
    RAISE EXCEPTION 'barcode_product_name_mismatch';
  END IF;

  v_unit := lower(btrim(coalesce(p_unit, '')));
  IF v_unit NOT IN ('g', 'ml')
     OR p_calories IS NULL OR p_calories < 1 OR p_calories > 900
     OR p_protein IS NULL OR p_protein < 0 OR p_protein > 100
     OR p_carbs IS NULL OR p_carbs < 0 OR p_carbs > 100
     OR p_fat IS NULL OR p_fat < 0 OR p_fat > 100
     OR p_fiber IS NULL OR p_fiber < 0 OR p_fiber > 100
     OR p_serving_amount IS NULL OR p_serving_amount <= 0 OR p_serving_amount > 2000 THEN
    RAISE EXCEPTION 'barcode_product_unreadable';
  END IF;

  SELECT *
  INTO v_existing
  FROM public.catalog_foods
  WHERE barcode = v_barcode
  LIMIT 1;
  IF FOUND THEN
    RETURN QUERY
    SELECT * FROM public.catalog_foods WHERE id = v_existing.id;
    RETURN;
  END IF;

  SELECT count(*)::INT
  INTO v_recent
  FROM public.catalog_food_registrations
  WHERE created_by = v_actor
    AND created_at > NOW() - INTERVAL '1 day';
  IF v_recent >= 20 THEN
    RAISE EXCEPTION 'barcode_product_invalid';
  END IF;

  v_brand := nullif(btrim(coalesce(p_brand, '')), '');
  IF v_brand IS NOT NULL AND char_length(v_brand) > 40 THEN
    v_brand := left(v_brand, 40);
  END IF;
  IF v_brand IS NOT NULL AND public.product_name_is_obscene(v_brand) THEN
    RAISE EXCEPTION 'barcode_product_obscene';
  END IF;

  v_id := 'bc_' || v_barcode;
  INSERT INTO public.catalog_foods (
    id, name_es, name_en, brand, barcode, region, category,
    calories_kcal, protein_g, carbs_g, fat_g, fiber_g,
    amount_unit, serving_amount, serving_label_es, serving_label_en,
    search_text, source
  ) VALUES (
    v_id,
    v_name,
    v_name,
    v_brand,
    v_barcode,
    'global',
    'empacado',
    round(p_calories, 1),
    round(p_protein, 1),
    round(p_carbs, 1),
    round(p_fat, 1),
    round(p_fiber, 1),
    v_unit,
    p_serving_amount,
    left(btrim(coalesce(p_serving_label, '')), 80),
    left(btrim(coalesce(p_serving_label, '')), 80),
    public.normalize_food_search(v_name || ' ' || coalesce(v_brand, '')),
    'user'
  );

  INSERT INTO public.catalog_food_registrations (barcode, created_by)
  VALUES (v_barcode, v_actor);

  RETURN QUERY
  SELECT * FROM public.catalog_foods WHERE id = v_id;
END;
$$;

REVOKE ALL ON FUNCTION public.product_name_is_obscene(TEXT) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.product_names_match(TEXT, TEXT) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.register_catalog_barcode_product(
  TEXT, TEXT, TEXT, TEXT, NUMERIC, NUMERIC, NUMERIC, NUMERIC, NUMERIC, TEXT, NUMERIC, TEXT
) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.register_catalog_barcode_product(
  TEXT, TEXT, TEXT, TEXT, NUMERIC, NUMERIC, NUMERIC, NUMERIC, NUMERIC, TEXT, NUMERIC, TEXT
) TO authenticated;
