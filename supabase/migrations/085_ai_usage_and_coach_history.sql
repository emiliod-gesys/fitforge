-- 085_ai_usage_and_coach_history.sql
-- Tablas y RPC 100% aditivos para cuotas diarias de IA en servidor e historial persistente del Coach.

create table if not exists public.ai_daily_usage (
  user_id uuid not null references auth.users(id) on delete cascade,
  usage_date date not null default (now() at time zone 'America/Mexico_City')::date,
  coach_messages integer not null default 0 check (coach_messages >= 0),
  vision_scans integer not null default 0 check (vision_scans >= 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, usage_date)
);

alter table public.ai_daily_usage enable row level security;

drop policy if exists "ai_daily_usage_select_own" on public.ai_daily_usage;
create policy "ai_daily_usage_select_own"
  on public.ai_daily_usage
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "ai_daily_usage_insert_own" on public.ai_daily_usage;
create policy "ai_daily_usage_insert_own"
  on public.ai_daily_usage
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "ai_daily_usage_update_own" on public.ai_daily_usage;
create policy "ai_daily_usage_update_own"
  on public.ai_daily_usage
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create or replace function public.get_or_increment_coach_usage(p_increment boolean default false)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := (select auth.uid());
  v_today date := (now() at time zone 'America/Mexico_City')::date;
  v_tier text := 'free';
  v_expires timestamptz;
  v_source text;
  v_limit integer;
  v_used integer := 0;
begin
  if v_uid is null then
    raise exception 'not_authenticated';
  end if;

  select coalesce(subscription_tier, 'free'), subscription_source, subscription_expires_at
    into v_tier, v_source, v_expires
    from public.profiles
   where id = v_uid;

  if v_source = 'courtesy' and v_expires is not null and v_expires <= now() then
    v_tier := 'free';
  end if;

  v_limit := case v_tier
    when 'gymrat_pro' then null
    when 'gymrat' then 30
    else 5
  end;

  insert into public.ai_daily_usage (user_id, usage_date, coach_messages, updated_at)
  values (v_uid, v_today, 0, now())
  on conflict (user_id, usage_date) do nothing;

  select coach_messages
    into v_used
    from public.ai_daily_usage
   where user_id = v_uid and usage_date = v_today;

  if p_increment then
    if v_limit is not null and v_used >= v_limit then
      return jsonb_build_object(
        'used', v_used,
        'limit', v_limit,
        'allowed', false
      );
    end if;

    update public.ai_daily_usage
       set coach_messages = coach_messages + 1,
           updated_at = now()
     where user_id = v_uid and usage_date = v_today
     returning coach_messages into v_used;
  end if;

  return jsonb_build_object(
    'used', coalesce(v_used, 0),
    'limit', v_limit,
    'allowed', (v_limit is null or coalesce(v_used, 0) <= v_limit)
  );
end;
$$;

revoke all on function public.get_or_increment_coach_usage(boolean) from public;
grant execute on function public.get_or_increment_coach_usage(boolean) to authenticated;

create table if not exists public.coach_messages (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  is_user boolean not null default false,
  content text,
  payload jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_coach_messages_user_created
  on public.coach_messages (user_id, created_at desc);

alter table public.coach_messages enable row level security;

drop policy if exists "coach_messages_select_own" on public.coach_messages;
create policy "coach_messages_select_own"
  on public.coach_messages
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "coach_messages_insert_own" on public.coach_messages;
create policy "coach_messages_insert_own"
  on public.coach_messages
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "coach_messages_update_own" on public.coach_messages;
create policy "coach_messages_update_own"
  on public.coach_messages
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "coach_messages_delete_own" on public.coach_messages;
create policy "coach_messages_delete_own"
  on public.coach_messages
  for delete
  to authenticated
  using ((select auth.uid()) = user_id);
