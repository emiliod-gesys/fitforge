-- Nota permanente de un ejercicio para cada usuario.
-- No pertenece a un entreno: se vuelve a ver y a editar cada vez que se abre.

create table if not exists public.user_exercise_notes (
  user_id uuid not null references auth.users(id) on delete cascade,
  exercise_id text not null,
  notes text not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, exercise_id),
  constraint user_exercise_notes_length check (char_length(notes) between 1 and 500)
);

alter table public.user_exercise_notes enable row level security;

drop policy if exists "user_exercise_notes_select_own" on public.user_exercise_notes;
create policy "user_exercise_notes_select_own"
  on public.user_exercise_notes
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "user_exercise_notes_insert_own" on public.user_exercise_notes;
create policy "user_exercise_notes_insert_own"
  on public.user_exercise_notes
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "user_exercise_notes_update_own" on public.user_exercise_notes;
create policy "user_exercise_notes_update_own"
  on public.user_exercise_notes
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "user_exercise_notes_delete_own" on public.user_exercise_notes;
create policy "user_exercise_notes_delete_own"
  on public.user_exercise_notes
  for delete
  to authenticated
  using ((select auth.uid()) = user_id);

grant select, insert, update, delete on public.user_exercise_notes to authenticated;
grant all on public.user_exercise_notes to service_role;

-- La nota más reciente de cada ejercicio pasa a ser la nota permanente.
insert into public.user_exercise_notes (user_id, exercise_id, notes, updated_at)
select distinct on (w.user_id, we.exercise_id)
  w.user_id,
  we.exercise_id,
  left(btrim(we.notes), 500),
  coalesce(w.completed_at, w.started_at, now())
from public.workout_exercises we
join public.workouts w on w.id = we.workout_id
where we.notes is not null
  and btrim(we.notes) <> ''
  and we.exercise_id <> ''
order by w.user_id, we.exercise_id, coalesce(w.completed_at, w.started_at) desc nulls last
on conflict (user_id, exercise_id) do nothing;
