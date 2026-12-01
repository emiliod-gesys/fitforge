-- Dumbbell sumo squat: one dumbbell held with both hands, wide stance.

INSERT INTO public.catalog_exercises (
  id, dataset_id, name_en, name_es,
  category, body_part, equipment, target_muscle, muscle_group,
  secondary_muscles, muscles,
  description_en, description_es,
  logging_type, load_mode, per_arm_weight, unilateral, weight_optional,
  image_url, gif_url, attribution, search_text
) VALUES (
  'ext_curated_dumbbell_sumo_squat',
  'curated_dumbbell_sumo_squat',
  'Dumbbell Sumo Squat',
  'Sentadilla sumo con mancuerna',
  'Piernas',
  'upper legs',
  'Mancuernas',
  'quads',
  'quads',
  '["glutes","adductors"]'::jsonb,
  '["Cuádriceps","Glúteos","Aductores"]'::jsonb,
  'Feet wider than shoulder width, toes turned out. Hold one dumbbell with both hands between your legs and squat down.',
  'Pies más anchos que los hombros y puntas hacia afuera. Sostén una mancuerna con ambas manos entre las piernas y baja en sentadilla.',
  'strength',
  'single_load',
  false,
  false,
  false,
  'https://cpxpqklbmiwguvuwifpd.supabase.co/storage/v1/object/public/exercise-media/curated/dumbbell-sumo-squat.jpg',
  NULL,
  'FORGEN',
  'dumbbell sumo squat sentadilla sumo con mancuerna cuadriceps gluteos aductores'
)
ON CONFLICT (id) DO UPDATE SET
  name_en = EXCLUDED.name_en,
  name_es = EXCLUDED.name_es,
  category = EXCLUDED.category,
  equipment = EXCLUDED.equipment,
  target_muscle = EXCLUDED.target_muscle,
  muscle_group = EXCLUDED.muscle_group,
  secondary_muscles = EXCLUDED.secondary_muscles,
  muscles = EXCLUDED.muscles,
  description_en = EXCLUDED.description_en,
  description_es = EXCLUDED.description_es,
  load_mode = EXCLUDED.load_mode,
  per_arm_weight = EXCLUDED.per_arm_weight,
  unilateral = EXCLUDED.unilateral,
  image_url = EXCLUDED.image_url,
  search_text = EXCLUDED.search_text;
