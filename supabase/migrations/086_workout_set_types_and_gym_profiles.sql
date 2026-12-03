-- 086_workout_set_types_and_gym_profiles.sql
-- Tipos de serie avanzados (normal, warmup, dropset, failure), rangos de reps y perfiles de equipo por gimnasio.

alter table public.workout_sets
  add column if not exists set_type text not null default 'normal';

do $$
begin
  if not exists (
    select 1
      from pg_constraint
     where conname = 'workout_sets_set_type_check'
  ) then
    alter table public.workout_sets
      add constraint workout_sets_set_type_check
      check (set_type in ('normal', 'warmup', 'dropset', 'failure'));
  end if;
end;
$$;

alter table public.routine_exercises
  add column if not exists target_rep_min integer,
  add column if not exists target_rep_max integer;

create table if not exists public.gym_profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  preset_code text not null default 'full_gym',
  name text not null,
  equipment_codes text[] not null default '{}',
  is_active boolean not null default true,
  updated_at timestamptz not null default now()
);

create index if not exists idx_gym_profiles_user
  on public.gym_profiles (user_id);

alter table public.gym_profiles enable row level security;

drop policy if exists "gym_profiles_select_own" on public.gym_profiles;
create policy "gym_profiles_select_own"
  on public.gym_profiles
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "gym_profiles_insert_own" on public.gym_profiles;
create policy "gym_profiles_insert_own"
  on public.gym_profiles
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "gym_profiles_update_own" on public.gym_profiles;
create policy "gym_profiles_update_own"
  on public.gym_profiles
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "gym_profiles_delete_own" on public.gym_profiles;
create policy "gym_profiles_delete_own"
  on public.gym_profiles
  for delete
  to authenticated
  using ((select auth.uid()) = user_id);
