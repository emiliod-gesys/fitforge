import 'package:shared_preferences/shared_preferences.dart';

import '../../models/exercise.dart';

enum GymEquipmentPreset {
  fullGym('full_gym'),
  dumbbellsOnly('dumbbells_only'),
  homeBodyweight('home_bodyweight');

  const GymEquipmentPreset(this.code);
  final String code;

  static GymEquipmentPreset fromCode(String? code) {
    for (final preset in values) {
      if (preset.code == code) return preset;
    }
    return GymEquipmentPreset.fullGym;
  }

  String label(String languageCode) {
    final isEn = languageCode == 'en';
    return switch (this) {
      GymEquipmentPreset.fullGym => isEn ? 'Full Gym' : 'Gimnasio completo',
      GymEquipmentPreset.dumbbellsOnly =>
        isEn ? 'Dumbbells & Bench' : 'Mancuernas y banco',
      GymEquipmentPreset.homeBodyweight =>
        isEn ? 'Home / Bodyweight' : 'Casa / Peso corporal',
    };
  }

  bool allowsExercise(Exercise exercise) {
    if (this == GymEquipmentPreset.fullGym) return true;
    final eq = exercise.equipment.map((e) => e.toLowerCase()).join(' ');
    final name = exercise.name.toLowerCase();
    final combined = '$eq $name';

    if (this == GymEquipmentPreset.homeBodyweight) {
      if (exercise.weightOptional) return true;
      return combined.contains('body') ||
          combined.contains('peso corporal') ||
          combined.contains('band') ||
          combined.contains('banda') ||
          combined.contains('push-up') ||
          combined.contains('flexion') ||
          combined.contains('pull-up') ||
          combined.contains('dominada') ||
          combined.contains('plank') ||
          combined.contains('plancha') ||
          (exercise.equipment.isEmpty &&
              !combined.contains('barbell') &&
              !combined.contains('barra') &&
              !combined.contains('machine') &&
              !combined.contains('máquina') &&
              !combined.contains('cable') &&
              !combined.contains('polea'));
    }

    // Dumbbells & bench
    if (GymEquipmentPreset.homeBodyweight.allowsExercise(exercise)) return true;
    return combined.contains('dumbbell') ||
        combined.contains('mancuerna') ||
        combined.contains('kettlebell') ||
        combined.contains('pesa rusa');
  }
}

enum QuickEquipmentFilter {
  all,
  barbell,
  dumbbell,
  machine,
  cable,
  bodyweight;

  String label(String languageCode) {
    final isEn = languageCode == 'en';
    return switch (this) {
      QuickEquipmentFilter.all => isEn ? 'All gear' : 'Todo equipo',
      QuickEquipmentFilter.barbell => isEn ? 'Barbell' : 'Barra',
      QuickEquipmentFilter.dumbbell => isEn ? 'Dumbbell' : 'Mancuerna',
      QuickEquipmentFilter.machine => isEn ? 'Machine' : 'Máquina',
      QuickEquipmentFilter.cable => isEn ? 'Cable' : 'Polea',
      QuickEquipmentFilter.bodyweight => isEn ? 'Bodyweight' : 'Corporal',
    };
  }

  bool matches(Exercise exercise) {
    if (this == QuickEquipmentFilter.all) return true;
    final hay = '${exercise.equipment.join(' ')} ${exercise.name}'.toLowerCase();
    return switch (this) {
      QuickEquipmentFilter.all => true,
      QuickEquipmentFilter.barbell =>
        hay.contains('barbell') || hay.contains('barra') || hay.contains('ez'),
      QuickEquipmentFilter.dumbbell =>
        hay.contains('dumbbell') ||
            hay.contains('mancuerna') ||
            hay.contains('kettlebell'),
      QuickEquipmentFilter.machine =>
        hay.contains('machine') ||
            hay.contains('máquina') ||
            hay.contains('maquina') ||
            hay.contains('smith') ||
            hay.contains('lever'),
      QuickEquipmentFilter.cable =>
        hay.contains('cable') || hay.contains('polea'),
      QuickEquipmentFilter.bodyweight =>
        exercise.weightOptional ||
            hay.contains('body') ||
            hay.contains('peso corporal') ||
            exercise.equipment.isEmpty,
    };
  }
}

class GymEquipmentProfileStore {
  static const _prefsKey = 'forgen_active_gym_preset_v1';

  Future<GymEquipmentPreset> loadActive() async {
    final prefs = await SharedPreferences.getInstance();
    return GymEquipmentPreset.fromCode(prefs.getString(_prefsKey));
  }

  Future<void> saveActive(GymEquipmentPreset preset) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, preset.code);
  }
}
