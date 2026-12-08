-- How the person heard about FORGEN, asked once during onboarding.

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS acquisition_source text;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'profiles_acquisition_source_check'
  ) THEN
    ALTER TABLE public.profiles
      ADD CONSTRAINT profiles_acquisition_source_check
      CHECK (
        acquisition_source IS NULL
        OR acquisition_source IN (
          'referral',
          'tiktok',
          'facebook',
          'instagram',
          'other'
        )
      );
  END IF;
END;
$$;

COMMENT ON COLUMN public.profiles.acquisition_source IS
  'How the person heard about FORGEN: referral, tiktok, facebook, instagram, or other.';
