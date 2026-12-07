-- Supabase da EXECUTE a anon y authenticated en cada función nueva de public, y
-- REVOKE ... FROM PUBLIC no lo quita. get_push_notification_secrets devolvía la
-- cuenta de servicio de Firebase a cualquiera con la llave pública. Solo la usa
-- send-social-push con la llave de servicio; las de referidos, el cron y otras
-- funciones SECURITY DEFINER.
REVOKE EXECUTE ON FUNCTION public.get_push_notification_secrets()
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_push_notification_secrets() TO service_role;

REVOKE EXECUTE ON FUNCTION public.sync_referral_entitlement(UUID)
  FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.sync_all_referral_entitlements()
  FROM PUBLIC, anon, authenticated;
