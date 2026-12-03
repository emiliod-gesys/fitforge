-- 088_nutrition_recipes_plans_micros.sql
-- Micronutrientes opcionales en food_entries, recetas/platos guardados en la nube y planes semanales de comida.

alter table public.food_entries
  add column if not exists sugar_g numeric,
  add column if not exists sodium_mg numeric,
  add column if not exists saturated_fat_g numeric;

create table if not exists public.user_saved_meals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  servings numeric not null default 1,
  calories_kcal integer not null check (calories_kcal >= 0),
  protein_g numeric not null default 0,
  carbs_g numeric not null default 0,
  fat_g numeric not null default 0,
  fiber_g numeric not null default 0,
  serving_description text,
  ingredients jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_user_saved_meals_user_created
  on public.user_saved_meals (user_id, created_at desc);

alter table public.user_saved_meals enable row level security;

drop policy if exists "user_saved_meals_select_own" on public.user_saved_meals;
create policy "user_saved_meals_select_own"
  on public.user_saved_meals
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "user_saved_meals_insert_own" on public.user_saved_meals;
create policy "user_saved_meals_insert_own"
  on public.user_saved_meals
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "user_saved_meals_update_own" on public.user_saved_meals;
create policy "user_saved_meals_update_own"
  on public.user_saved_meals
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "user_saved_meals_delete_own" on public.user_saved_meals;
create policy "user_saved_meals_delete_own"
  on public.user_saved_meals
  for delete
  to authenticated
  using ((select auth.uid()) = user_id);

create table if not exists public.meal_plans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  daily_calories integer not null,
  daily_protein_g integer not null,
  plan_json jsonb not null,
  created_at timestamptz not null default now()
);

create index if not exists idx_meal_plans_user_created
  on public.meal_plans (user_id, created_at desc);

alter table public.meal_plans enable row level security;

drop policy if exists "meal_plans_select_own" on public.meal_plans;
create policy "meal_plans_select_own"
  on public.meal_plans
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "meal_plans_insert_own" on public.meal_plans;
create policy "meal_plans_insert_own"
  on public.meal_plans
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "meal_plans_update_own" on public.meal_plans;
create policy "meal_plans_update_own"
  on public.meal_plans
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "meal_plans_delete_own" on public.meal_plans;
create policy "meal_plans_delete_own"
  on public.meal_plans
  for delete
  to authenticated
  using ((select auth.uid()) = user_id);
