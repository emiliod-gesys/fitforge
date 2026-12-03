import 'exercise_catalog_source.dart';

class AppConstants {
  static const appName = 'FORGEN';
  static const wgerApiBase = 'https://wger.de/api/v2';

  static const exerciseCatalogSource = ExerciseCatalogSource.bundled;

  /// Solo aplica al catálogo wger legacy.
  static const catalogRequireVisualMedia = true;
  static const defaultRestSeconds = 90;
  static const defaultSets = 3;
  static const defaultReps = 10;

  static const muscleGroups = [
    'Pecho',
    'Espalda',
    'Hombros',
    'Bíceps',
    'Tríceps',
    'Piernas',
    'Glúteos',
    'Abdominales',
    'Antebrazos',
    'Cardio',
  ];

  static const muscleRecoveryHours = <String, int>{
    'Pecho': 60,
    'Espalda': 64,
    'Hombros': 48,
    'Bíceps': 38,
    'Tríceps': 42,
    'Piernas': 78,
    'Glúteos': 72,
    'Abdominales': 32,
    'Antebrazos': 36,
    'Cardio': 36,
  };
}
