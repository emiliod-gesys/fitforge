/// El usuario confirma que confía en su medición antes de usar masa magra.
enum RestingEnergyMethod { mifflin, katch, cunningham }

/// Trabajo no representado por los pasos (p. ej., levantar y mover cargas).
enum PhysicalWork { none, moderate, heavy }

class NutritionPreferences {
  static const automaticCredit = -1;

  final RestingEnergyMethod method;
  final int? nonTrainingSteps;
  final PhysicalWork physicalWork;
  final int workoutCreditPct;

  /// Mantenimiento TOTAL diario confirmado, no un porcentaje sobre la TMB.
  final int? adaptiveTdeeKcal;
  final DateTime? adaptiveAppliedAt;

  const NutritionPreferences({
    this.method = RestingEnergyMethod.mifflin,
    this.nonTrainingSteps,
    this.physicalWork = PhysicalWork.none,
    this.workoutCreditPct = 100,
    this.adaptiveTdeeKcal,
    this.adaptiveAppliedAt,
  });

  factory NutritionPreferences.fromJson(Map<String, dynamic> row) {
    final steps = (row['non_training_steps'] as num?)?.toInt();
    final maintenance = (row['adaptive_tdee_kcal'] as num?)?.toInt();
    return NutritionPreferences(
      method: RestingEnergyMethod.values
              .asNameMap()[row['resting_energy_method']] ??
          RestingEnergyMethod.mifflin,
      nonTrainingSteps: steps?.clamp(0, 50000),
      physicalWork: PhysicalWork.values.asNameMap()[row['physical_work']] ??
          PhysicalWork.none,
      workoutCreditPct:
          (row['workout_credit_pct'] as num?)?.toInt().clamp(-1, 100) ?? 100,
      adaptiveTdeeKcal:
          maintenance != null && maintenance >= 1100 && maintenance <= 6000
              ? maintenance
              : null,
      adaptiveAppliedAt:
          DateTime.tryParse(row['adaptive_applied_at'] as String? ?? ''),
    );
  }

  Map<String, dynamic> toJson() => {
        'resting_energy_method': method.name,
        'non_training_steps': nonTrainingSteps,
        'physical_work': physicalWork.name,
        'workout_credit_pct': workoutCreditPct,
        'adaptive_tdee_kcal': adaptiveTdeeKcal,
        'adaptive_applied_at': adaptiveAppliedAt?.toUtc().toIso8601String(),
      };

  bool calibratedFor(DateTime day) {
    if (adaptiveTdeeKcal == null) return false;
    final since = adaptiveAppliedAt?.toLocal();
    return since == null ||
        !day.isBefore(DateTime(since.year, since.month, since.day));
  }
}
