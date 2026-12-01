-- One-time 7-day Gymrat Pro courtesy, offered at the end of onboarding
-- when the person stays on the free plan. It never charges and cannot
-- replace a store, referral, or existing courtesy plan.

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS pro_trial_claimed_at timestamptz;

COMMENT ON COLUMN public.profiles.pro_trial_claimed_at IS
  'When the one-time 7-day Gymrat Pro onboarding trial was accepted. Null if never claimed.';

CREATE OR REPLACE FUNCTION public.claim_onboarding_pro_trial()
RETURNS timestamptz
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_id uuid := auth.uid();
  v_tier text;
  v_source text;
  v_claimed timestamptz;
  v_expires timestamptz;
BEGIN
  IF v_id IS NULL THEN
    RAISE EXCEPTION 'not authenticated';
  END IF;

  SELECT subscription_tier, subscription_source, pro_trial_claimed_at
  INTO v_tier, v_source, v_claimed
  FROM public.profiles
  WHERE id = v_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'profile not found';
  END IF;

  IF v_claimed IS NOT NULL
     OR v_tier IS DISTINCT FROM 'free'
     OR v_source IS NOT NULL THEN
    RETURN NULL;
  END IF;

  v_expires := now() + interval '7 days';

  UPDATE public.profiles
  SET subscription_tier = 'gymrat_pro',
      subscription_source = 'courtesy',
      subscription_product_id = NULL,
      subscription_expires_at = v_expires,
      pro_trial_claimed_at = now(),
      updated_at = now()
  WHERE id = v_id;

  RETURN v_expires;
END;
$$;

REVOKE ALL ON FUNCTION public.claim_onboarding_pro_trial() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.claim_onboarding_pro_trial() TO authenticated;
