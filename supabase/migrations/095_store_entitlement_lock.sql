-- One store purchase belongs to one FORGEN account.
-- The signed-in user can no longer write their own plan from the app.
-- Courtesy, referral, and this claim function still can: they run as the
-- function owner, not as the authenticated role.

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;

CREATE TABLE IF NOT EXISTS public.store_entitlements (
  token_hash text PRIMARY KEY,
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  product_id text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.store_entitlements ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.store_entitlements FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.protect_subscription_billing()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF TG_OP <> 'UPDATE' THEN
    RETURN NEW;
  END IF;
  IF current_user IN ('authenticated', 'anon') THEN
    NEW.subscription_tier := OLD.subscription_tier;
    NEW.subscription_source := OLD.subscription_source;
    NEW.subscription_product_id := OLD.subscription_product_id;
    NEW.subscription_expires_at := OLD.subscription_expires_at;
    NEW.pro_trial_claimed_at := OLD.pro_trial_claimed_at;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS profiles_protect_subscription_billing ON public.profiles;
CREATE TRIGGER profiles_protect_subscription_billing
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW
  EXECUTE FUNCTION public.protect_subscription_billing();

CREATE OR REPLACE FUNCTION public.claim_store_entitlement(
  p_token text,
  p_product_id text,
  p_purchased_at timestamptz
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_id uuid := auth.uid();
  v_hash text;
  v_owner uuid;
  v_source text;
  v_tier text;
  v_expires timestamptz;
BEGIN
  IF v_id IS NULL OR p_token IS NULL OR length(trim(p_token)) < 8 THEN
    RETURN false;
  END IF;
  IF p_product_id NOT IN ('forgen.gymrat.monthly', 'forgen.gymrat_pro.monthly') THEN
    RETURN false;
  END IF;

  v_hash := encode(extensions.digest(trim(p_token), 'sha256'), 'hex');

  SELECT user_id INTO v_owner
  FROM public.store_entitlements
  WHERE token_hash = v_hash
  FOR UPDATE;

  IF v_owner IS NOT NULL AND v_owner <> v_id THEN
    RETURN false;
  END IF;

  SELECT subscription_source INTO v_source
  FROM public.profiles
  WHERE id = v_id
  FOR UPDATE;

  IF NOT FOUND OR v_source = 'courtesy' THEN
    RETURN false;
  END IF;

  v_tier := CASE p_product_id
    WHEN 'forgen.gymrat.monthly' THEN 'gymrat'
    ELSE 'gymrat_pro'
  END;

  v_expires := COALESCE(p_purchased_at, now()) + interval '33 days';
  IF v_expires <= now() THEN
    v_expires := now() + interval '33 days';
  END IF;

  IF v_owner IS NULL THEN
    INSERT INTO public.store_entitlements (token_hash, user_id, product_id)
    VALUES (v_hash, v_id, p_product_id);
  END IF;

  UPDATE public.profiles
  SET subscription_tier = v_tier,
      subscription_source = 'iap',
      subscription_product_id = p_product_id,
      subscription_expires_at = v_expires,
      updated_at = now()
  WHERE id = v_id;

  RETURN true;
END;
$$;

REVOKE ALL ON FUNCTION public.claim_store_entitlement(text, text, timestamptz) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.claim_store_entitlement(text, text, timestamptz) TO authenticated;
