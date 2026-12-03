-- 087_body_measurements_and_photos.sql
-- Índice para perímetros corporales y tabla aditiva para fotos comparativas de progreso físico + análisis IA.

create index if not exists idx_body_measurements_user_type_measured
  on public.body_measurements (user_id, type, measured_at desc);

create table if not exists public.progress_photos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  taken_at timestamptz not null default now(),
  local_path text,
  weight_kg numeric,
  note text,
  ai_summary jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_progress_photos_user_taken
  on public.progress_photos (user_id, taken_at desc);

alter table public.progress_photos enable row level security;

drop policy if exists "progress_photos_select_own" on public.progress_photos;
create policy "progress_photos_select_own"
  on public.progress_photos
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "progress_photos_insert_own" on public.progress_photos;
create policy "progress_photos_insert_own"
  on public.progress_photos
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "progress_photos_update_own" on public.progress_photos;
create policy "progress_photos_update_own"
  on public.progress_photos
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "progress_photos_delete_own" on public.progress_photos;
create policy "progress_photos_delete_own"
  on public.progress_photos
  for delete
  to authenticated
  using ((select auth.uid()) = user_id);
