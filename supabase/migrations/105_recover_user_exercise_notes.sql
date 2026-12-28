-- Recupera notas que quedaron solo en un entreno y no pasaron a la nota permanente.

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
