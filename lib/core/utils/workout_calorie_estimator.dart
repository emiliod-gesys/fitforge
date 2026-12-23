import 'dart:math' as math;

import '../../models/body_metric.dart';
import '../../models/exercise.dart';
import '../../models/exercise_logging.dart';
import '../../models/profile.dart';
import '../../models/workout.dart';
import '../hyrox/hyrox_exercise_ids.dart';
import '../runner/runner_exercise_ids.dart';
import '../runner/runner_tracking.dart';
import 'bmr_calculator.dart';
import 'exercise_load.dart';
import 'exercise_logging_resolver.dart';
import 'muscle_subcategory.dart';
import 'superset_groups.dart';
import 'workout_duration_guard.dart';

part 'workout_calorie_blocks.dart';
part 'workout_calorie_cardio.dart';
part 'workout_calorie_strength.dart';

/// Kcal activas netas. Los MET del Compendium 2024 son referencias de
/// actividad poblacionales; no miden el gasto individual ni el EPOC.
abstract final class WorkoutCalorieEstimator {
  /// Compatibilidad con resúmenes antiguos sin detalle por ejercicio.
  /// Un ritmo, si existe, se aplica exclusivamente a los segundos de cardio.
  static WorkoutCalorieEstimate estimate({
    required int durationMinutes,
    required double totalVolumeKg,
    required int completedSets,
    required int totalReps,
    UserProfile? profile,
    Map<String, BodyMetricSnapshot>? bodyMetrics,
    int cardioDurationSeconds = 0,
    double? runningPaceSecPerKm,
  }) {
    final energy = _Energy(profile, bodyMetrics);
    final cardio = cardioDurationSeconds
        .clamp(0, WorkoutDurationGuard.maxEnduranceMinutes * 60)
        .toDouble();
    final limit = durationMinutes > 0 ? durationMinutes * 60.0 : cardio;
    final strength = completedSets > 0 &&
        (cardio == 0 || totalReps > 0 || totalVolumeKg > 0);
    final lifting = strength
        ? math
            .max(limit - cardio, 0.0)
            .clamp(0.0, WorkoutDurationGuard.maxStrengthMinutes * 60.0)
        : 0.0;
    if (lifting > 0) {
      energy.add(
        lifting,
        _intensityMet(
          totalVolumeKg: _positive(totalVolumeKg),
          durationMinutes: (lifting / 60).ceil(),
          completedSets: completedSets,
          totalReps: totalReps,
        ),
        40,
      );
    }
    if (cardio > 0) {
      energy.add(
        math.min(cardio, limit),
        _positive(runningPaceSecPerKm) > 0
            ? runningMetFromPaceSecPerKm(runningPaceSecPerKm!)
            : 4.5,
        45,
      );
    }
    return energy.finish();
  }

  /// Recalcula al terminar. [totalVolumeKg] se conserva por compatibilidad:
  /// el total histórico puede mezclar kg·m con kg·reps y no se vuelve a sumar.
  static WorkoutCalorieEstimate estimateForWorkout({
    required Workout workout,
    required int durationMinutes,
    required double totalVolumeKg,
    UserProfile? profile,
    Map<String, BodyMetricSnapshot>? bodyMetrics,
    Iterable<Exercise> catalog = const [],
    Map<String, bool> perArmOverrides = const {},
    Iterable<PersonalRecord> personalRecords = const [],
    Map<String, double> wattsBySetId = const {},
  }) {
    return _estimateBlocks(
      workout: workout,
      durationMinutes: durationMinutes,
      energy: _Energy(profile, bodyMetrics),
      catalog: catalog,
      perArmOverrides: perArmOverrides,
      personalRecords: personalRecords,
      wattsBySetId: wattsBySetId,
    );
  }

  /// Para lecturas históricas: un cero guardado también es un resultado.
  /// No se inventan MET ni se recalcula con el peso actual si ya hay kcal.
  static WorkoutCalorieEstimate resolvedEstimate({
    required Workout workout,
    UserProfile? profile,
    Map<String, BodyMetricSnapshot>? bodyMetrics,
    Iterable<Exercise> catalog = const [],
  }) {
    final stored = workout.activeCaloriesKcal;
    if (stored != null && stored >= 0) {
      return WorkoutCalorieEstimate(
        caloriesKcal: stored,
        confidencePct: workout.calorieConfidencePct ?? 50,
      );
    }

    if (workout.exercises.isNotEmpty) {
      return estimateForWorkout(
        workout: workout,
        durationMinutes: workout.durationMinutes,
        totalVolumeKg: workout.totalVolume,
        profile: profile,
        bodyMetrics: bodyMetrics,
        catalog: catalog,
      );
    }

    if (isRunnerSummaryWorkout(workout)) {
      return _runnerSummary(workout, _Energy(profile, bodyMetrics));
    }

    return estimateFromSummary(
      durationMinutes: workout.durationMinutes,
      totalVolumeKg: workout.totalVolume,
      profile: profile,
      bodyMetrics: bodyMetrics,
    );
  }

  static int resolvedActiveCalories({
    required Workout workout,
    UserProfile? profile,
    Map<String, BodyMetricSnapshot>? bodyMetrics,
    Iterable<Exercise> catalog = const [],
  }) {
    return resolvedEstimate(
          workout: workout,
          profile: profile,
          bodyMetrics: bodyMetrics,
          catalog: catalog,
        ).caloriesKcal ??
        0;
  }

  /// Entreno runner cargado solo con campos de resumen (sin series en memoria).
  static bool isRunnerSummaryWorkout(Workout workout) {
    return workout.runnerAvgPaceSecPerKm != null ||
        workout.runnerRoute.isNotEmpty ||
        workout.runnerSplits.isNotEmpty;
  }

  /// Estimación a partir del resumen guardado (sin detalle de series).
  static WorkoutCalorieEstimate estimateFromSummary({
    required int durationMinutes,
    required double totalVolumeKg,
    UserProfile? profile,
    Map<String, BodyMetricSnapshot>? bodyMetrics,
  }) {
    if (durationMinutes < 1) {
      return const WorkoutCalorieEstimate.unavailable();
    }
    final estimatedSets = (durationMinutes / 2.5).round().clamp(1, 80);
    final avgRepsPerSet = totalVolumeKg > 0
        ? (totalVolumeKg / estimatedSets / 40).clamp(4, 12).round()
        : 8;
    return estimate(
      durationMinutes: durationMinutes,
      totalVolumeKg: totalVolumeKg,
      completedSets: estimatedSets,
      totalReps: estimatedSets * avgRepsPerSet,
      profile: profile,
      bodyMetrics: bodyMetrics,
    );
  }

  static int completedCardioDurationSeconds(Workout workout) {
    var total = 0;
    for (final ex in workout.exercises) {
      final mode = _exerciseMode(ex, null);
      for (final set in ex.sets) {
        if (!set.completed || !(mode?.isCardio ?? set.isCardio)) continue;
        total += math.max(0, set.durationSeconds ?? 0);
      }
    }
    return total;
  }

  static int resolveDurationMinutes({
    required Workout workout,
    required int wallClockMinutes,
  }) {
    if (wallClockMinutes >= 1) return wallClockMinutes;

    final cardioSeconds = completedCardioDurationSeconds(workout);
    if (cardioSeconds >= 60) {
      return (cardioSeconds / 60).ceil().clamp(1, 999);
    }

    return wallClockMinutes;
  }

  /// Solo para desplazamiento a pie (incluye el intervalo de caminata).
  static double runningMetFromPaceSecPerKm(double paceSecPerKm) {
    if (_positive(paceSecPerKm) == 0) return 4.5;
    return _footMet(3600 / paceSecPerKm, 0);
  }

  /// Aproximación anterior por densidad, solo si no hay series individuales.
  static double _intensityMet({
    required double totalVolumeKg,
    required int durationMinutes,
    required int completedSets,
    required int totalReps,
  }) {
    const baseMet = 3.5;
    const maxMet = 6.0;

    final volumePerMin = totalVolumeKg / durationMinutes;
    final setsPerMin = completedSets / durationMinutes;
    final repsPerMin = totalReps / durationMinutes;

    final volumeFactor = ((volumePerMin - 40) / 150).clamp(0.0, 1.0);
    final paceFactor = ((setsPerMin - 0.12) / 0.4).clamp(0.0, 1.0);
    final repFactor = ((repsPerMin - 4) / 16).clamp(0.0, 1.0);

    final intensity = volumeFactor * 0.45 + paceFactor * 0.35 + repFactor * 0.2;
    return baseMet + intensity * (maxMet - baseMet);
  }
}

class WorkoutCalorieEstimate {
  final int? caloriesKcal;
  final bool usedDefaultWeight;

  /// MET bruto medio ponderado por tiempo contabilizado, sin inactividad.
  final double? met;

  /// Calidad de los datos de entrada, no una probabilidad ni precisión clínica.
  final int confidencePct;

  const WorkoutCalorieEstimate({
    required this.caloriesKcal,
    this.usedDefaultWeight = false,
    this.met,
    this.confidencePct = 50,
  }) : assert(confidencePct >= 0 && confidencePct <= 100);

  const WorkoutCalorieEstimate.unavailable()
      : caloriesKcal = null,
        usedDefaultWeight = false,
        met = null,
        confidencePct = 0;

  bool get isAvailable => caloriesKcal != null;
}

double _positive(double? value) =>
    value != null && value.isFinite && value > 0 ? value : 0.0;

/// Acumula sin redondear ni descontar el reposo entre bloques.
class _Energy {
  final double? _weight;
  final double? _bmr;
  double _seconds = 0;
  double _metSeconds = 0;
  double _qualitySeconds = 0;

  _Energy(UserProfile? profile, Map<String, BodyMetricSnapshot>? metrics)
      : _weight = BmrCalculator.resolveWeightKg(profile, metrics),
        _bmr = BmrCalculator.calculate(profile: profile, snapshots: metrics);

  bool get _useDefault => _weight == null || !_weight.isFinite;
  double get kg => _useDefault ? 70.0 : _weight!;

  void add(double seconds, double met, int quality) {
    if (seconds <= 0) return;
    _seconds += seconds;
    _metSeconds += met * seconds;
    _qualitySeconds += quality * seconds;
  }

  WorkoutCalorieEstimate finish({bool compressed = false}) {
    if (_seconds <= 0) return const WorkoutCalorieEstimate.unavailable();
    // Misma convención histórica: 1 MET ≈ 1 kcal/kg/h. La meta diaria ya
    // contiene la TMB. Se descuenta una vez y solo durante el tiempo integrado.
    final restingPerHour = _positive(_bmr) > 0 ? _bmr! / 24 : kg;
    final net = (_metSeconds * kg - restingPerHour * _seconds) / 3600;
    final quality = _qualitySeconds / _seconds -
        (_useDefault ? 15 : 0) -
        (compressed ? 10 : 0);
    return WorkoutCalorieEstimate(
      caloriesKcal: net.clamp(0.0, 9999.0).round(),
      usedDefaultWeight: _useDefault,
      met: _metSeconds / _seconds,
      confidencePct: quality.round().clamp(0, 100),
    );
  }
}
