import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/exercise.dart';
import '../../models/profile.dart';
import '../../models/workout.dart';
import 'rank_lift.dart';
import 'rank_muscle.dart';

/// Mismos rangos que el emblema de nivel y los hitos: Bronce → Inmortal.
enum MuscleLeague {
  unranked(0),
  bronze(1),
  silver(2),
  gold(3),
  platinum(4),
  diamond(5),
  master(6),
  grandmaster(7),
  legend(8),
  mythic(9),
  immortal(10);

  final int tierIndex;

  const MuscleLeague(this.tierIndex);

  String label(String languageCode) {
    final isEn = languageCode == 'en';
    return switch (this) {
      MuscleLeague.unranked => isEn ? 'Unranked' : 'Sin rango',
      MuscleLeague.bronze => isEn ? 'Bronze' : 'Bronce',
      MuscleLeague.silver => isEn ? 'Silver' : 'Plata',
      MuscleLeague.gold => isEn ? 'Gold' : 'Oro',
      MuscleLeague.platinum => isEn ? 'Platinum' : 'Platino',
      MuscleLeague.diamond => isEn ? 'Diamond' : 'Diamante',
      MuscleLeague.master => isEn ? 'Master' : 'Maestro',
      MuscleLeague.grandmaster => isEn ? 'Grandmaster' : 'Gran maestro',
      MuscleLeague.legend => isEn ? 'Legend' : 'Leyenda',
      MuscleLeague.mythic => isEn ? 'Mythic' : 'Mítico',
      MuscleLeague.immortal => isEn ? 'Immortal' : 'Inmortal',
    };
  }

  Color get color => switch (this) {
        MuscleLeague.unranked => const Color(0xFF4B5058),
        MuscleLeague.bronze => const Color(0xFFC47D4E),
        MuscleLeague.silver => const Color(0xFFC5CDD6),
        MuscleLeague.gold => const Color(0xFFE6C35C),
        MuscleLeague.platinum => const Color(0xFF8FD0E0),
        MuscleLeague.diamond => const Color(0xFF4A9EFF),
        MuscleLeague.master => const Color(0xFF9B6DFF),
        MuscleLeague.grandmaster => const Color(0xFFE84868),
        MuscleLeague.legend => const Color(0xFFF5A524),
        MuscleLeague.mythic => const Color(0xFFC084FC),
        MuscleLeague.immortal => const Color(0xFF22D3EE),
      };

  /// Intensidad normalizada 0..1 para colorear el maniquí anatómico.
  double get heatmapIntensity => switch (this) {
        MuscleLeague.unranked => 0.0,
        MuscleLeague.bronze => 0.12,
        MuscleLeague.silver => 0.22,
        MuscleLeague.gold => 0.32,
        MuscleLeague.platinum => 0.42,
        MuscleLeague.diamond => 0.52,
        MuscleLeague.master => 0.64,
        MuscleLeague.grandmaster => 0.74,
        MuscleLeague.legend => 0.84,
        MuscleLeague.mythic => 0.92,
        MuscleLeague.immortal => 1.0,
      };
}

class MuscleRankScore {
  final String muscle;
  final MuscleLeague league;
  final int division; // Reservado. Los rangos de Forgen no usan división I–III.
  final double points; // 0..100
  final double? bestRatioToBodyweight;
  final String? topExerciseName;
  final bool bestLiftAdjusted;
  final int weeklyEffectiveSets;

  const MuscleRankScore({
    required this.muscle,
    required this.league,
    required this.division,
    required this.points,
    this.bestRatioToBodyweight,
    this.topExerciseName,
    this.bestLiftAdjusted = false,
    this.weeklyEffectiveSets = 0,
  });

  String formattedRank(String languageCode) => league.label(languageCode);
}

class SymmetrySummary {
  final Map<String, MuscleRankScore> byMuscle;
  final MuscleRankScore overall;
  final int symmetryPercent;
  final String? imbalanceHintEs;
  final String? imbalanceHintEn;

  const SymmetrySummary({
    required this.overall,
    required this.byMuscle,
    required this.symmetryPercent,
    this.imbalanceHintEs,
    this.imbalanceHintEn,
  });

  String? imbalanceHint(String languageCode) =>
      languageCode == 'en' ? imbalanceHintEn : imbalanceHintEs;
}

abstract final class MuscleRankCalculator {
  static const rankedMuscles = <String>[
    'Pecho',
    'Espalda',
    'Hombros',
    'Bíceps',
    'Tríceps',
    'Cuádriceps',
    'Femorales',
    'Gemelos',
    'Glúteos',
    'Abdominales',
    'Antebrazos',
  ];

  /// Ratio 1RM / peso corporal que vale 100 puntos. Mítico empieza en el 80 %
  /// de esa marca, así que pide un levantamiento de élite y no uno habitual de gimnasio.
  static const _maleTopRatio = <String, double>{
    'Pecho': 2.25,
    'Espalda': 2.55,
    'Hombros': 1.55,
    'Bíceps': 1.15,
    'Tríceps': 2.20,
    'Cuádriceps': 3.70,
    'Femorales': 2.40,
    'Gemelos': 4.20,
    'Glúteos': 3.40,
    'Abdominales': 1.50,
    'Antebrazos': 1.25,
  };

  static SymmetrySummary evaluate({
    required List<PersonalRecord> personalRecords,
    required List<Workout> recentWorkouts,
    required List<Exercise> catalog,
    double? bodyWeightKg,
    Gender? gender,
    DateTime? now,
  }) {
    final bw = (bodyWeightKg != null && bodyWeightKg >= 35) ? bodyWeightKg : 75.0;
    final genderScale = gender == Gender.female ? 0.72 : 1.0;
    final clock = now ?? DateTime.now();
    final weekAgo = clock.subtract(const Duration(days: 7));

    // 1. Contabilizar series efectivas de los últimos 7 días por grupo muscular.
    final weeklySets = <String, double>{
      for (final m in rankedMuscles) m: 0,
    };
    for (final w in recentWorkouts) {
      final completedAt = w.completedAt;
      if (completedAt == null || completedAt.isBefore(weekAgo)) continue;
      for (final ex in w.exercises) {
        final effectiveCount =
            ex.sets.where((s) => s.completed && !s.isWarmup && !s.isCardio).length;
        if (effectiveCount == 0) continue;
        final groups = RankMuscle.primaryGroups(
          exerciseName: ex.exerciseName,
          exerciseId: ex.exerciseId,
          catalog: catalog,
        );
        for (final group in groups) {
          if (!weeklySets.containsKey(group)) continue;
          weeklySets[group] = weeklySets[group]! + effectiveCount;
        }
      }
    }

    // 2. Mejor 1RM comparable: peso libre tal cual; prensa/hack y poleas de
    // brazos con el descuento mecánico. Las demás máquinas no cuentan.
    final bestOneRm = <String, double>{};
    final bestExercise = <String, String>{};
    final bestAdjusted = <String, bool>{};

    void consider({
      required String exerciseName,
      required String exerciseId,
      required double loggedWeightKg,
      required int reps,
    }) {
      final lift = RankLift.comparableOneRm(
        exerciseName: exerciseName,
        exerciseId: exerciseId,
        catalog: catalog,
        loggedWeightKg: loggedWeightKg,
        reps: reps,
        bodyWeightKg: bw,
      );
      if (lift == null || lift.oneRmKg <= 0) return;

      final groups = RankMuscle.primaryGroups(
        exerciseName: exerciseName,
        exerciseId: exerciseId,
        catalog: catalog,
      );
      for (final g in groups) {
        if (!rankedMuscles.contains(g)) continue;
        if (lift.onlyMuscles != null && !lift.onlyMuscles!.contains(g)) continue;
        if (lift.oneRmKg <= (bestOneRm[g] ?? 0)) continue;
        bestOneRm[g] = lift.oneRmKg;
        bestExercise[g] = exerciseName;
        bestAdjusted[g] = lift.mechanicallyAdjusted;
      }
    }

    for (final pr in personalRecords) {
      if (pr.isCardio || pr.reps <= 0) continue;
      consider(
        exerciseName: pr.exerciseName,
        exerciseId: pr.exerciseId,
        loggedWeightKg: pr.weight ?? 0,
        reps: pr.reps,
      );
    }

    for (final w in recentWorkouts) {
      if (w.completedAt == null) continue;
      for (final ex in w.exercises) {
        for (final s in ex.sets) {
          if (!s.completed || s.isWarmup || s.isCardio || s.reps <= 0) continue;
          consider(
            exerciseName: ex.exerciseName,
            exerciseId: ex.exerciseId,
            loggedWeightKg: s.weight ?? 0,
            reps: s.reps,
          );
        }
      }
    }

    final byMuscle = <String, MuscleRankScore>{};
    for (final m in rankedMuscles) {
      final oneRm = bestOneRm[m] ?? 0;
      final setsCount = weeklySets[m]!.round();
      if (oneRm <= 0) {
        byMuscle[m] = MuscleRankScore(
          muscle: m,
          league: MuscleLeague.unranked,
          division: 0,
          points: 0,
          weeklyEffectiveSets: setsCount,
        );
        continue;
      }

      final ratio = oneRm / bw;
      final topTarget = (_maleTopRatio[m] ?? 1.5) * genderScale;
      final points = ((ratio / topTarget) * 100.0).clamp(6.0, 100.0);
      final tier = leagueFromPoints(points);
      byMuscle[m] = MuscleRankScore(
        muscle: m,
        league: tier.league,
        division: tier.division,
        points: points,
        bestRatioToBodyweight: ratio,
        topExerciseName: bestExercise[m],
        bestLiftAdjusted: bestAdjusted[m] ?? false,
        weeklyEffectiveSets: setsCount,
      );
    }

    final activeScores = byMuscle.values
        .where((s) => s.league != MuscleLeague.unranked)
        .toList();
    final avgPoints = activeScores.isEmpty
        ? 0.0
        : byMuscle.values.fold<double>(0, (sum, s) => sum + s.points) /
            rankedMuscles.length;
    final overallTier = activeScores.isEmpty
        ? (league: MuscleLeague.unranked, division: 0)
        : leagueFromPoints(avgPoints);
    final overall = MuscleRankScore(
      muscle: 'Global',
      league: overallTier.league,
      division: overallTier.division,
      points: avgPoints,
      weeklyEffectiveSets:
          weeklySets.values.fold<double>(0, (a, b) => a + b).round(),
    );

    final symmetryPct = _computeSymmetryPercent(byMuscle);
    final hints = _detectImbalance(byMuscle);

    return SymmetrySummary(
      overall: overall,
      byMuscle: byMuscle,
      symmetryPercent: symmetryPct,
      imbalanceHintEs: hints.es,
      imbalanceHintEn: hints.en,
    );
  }

  static const _forgenTiers = <MuscleLeague>[
    MuscleLeague.bronze,
    MuscleLeague.silver,
    MuscleLeague.gold,
    MuscleLeague.platinum,
    MuscleLeague.diamond,
    MuscleLeague.master,
    MuscleLeague.grandmaster,
    MuscleLeague.legend,
    MuscleLeague.mythic,
    MuscleLeague.immortal,
  ];

  /// Reparte 0–100 en los 10 rangos de Forgen, de Bronce a Inmortal.
  static ({MuscleLeague league, int division}) leagueFromPoints(double points) {
    if (points <= 0) return (league: MuscleLeague.unranked, division: 0);
    final index = ((points.clamp(0.0, 100.0) - 0.0001) / 10).floor().clamp(0, 9);
    return (league: _forgenTiers[index], division: 0);
  }

  static int _computeSymmetryPercent(Map<String, MuscleRankScore> byMuscle) {
    const coreMajor = [
      'Pecho',
      'Espalda',
      'Hombros',
      'Cuádriceps',
      'Femorales',
      'Gemelos',
      'Glúteos',
      'Bíceps',
      'Tríceps',
    ];
    final vals = coreMajor.map((m) => byMuscle[m]?.points ?? 0.0).toList();
    final nonZero = vals.where((v) => v > 0).length;
    if (nonZero < 2) return 0;

    final mean = vals.fold<double>(0, (a, b) => a + b) / vals.length;
    if (mean <= 0) return 0;
    final variance = vals.fold<double>(
          0,
          (sum, v) => sum + (v - mean) * (v - mean),
        ) /
        vals.length;
    final stdDev = math.sqrt(variance);
    final cv = (stdDev / mean).clamp(0.0, 1.0);
    return ((1.0 - cv * 0.85) * 100).round().clamp(15, 99);
  }

  static ({String? es, String? en}) _detectImbalance(
    Map<String, MuscleRankScore> byMuscle,
  ) {
    final ranked = byMuscle.values
        .where((s) => s.points > 0)
        .toList()
      ..sort((a, b) => b.points.compareTo(a.points));
    if (ranked.length < 2) return (es: null, en: null);

    final chest = byMuscle['Pecho']?.points ?? 0;
    final back = byMuscle['Espalda']?.points ?? 0;
    if ((chest - back).abs() >= 18 && (chest > 0 || back > 0)) {
      if (chest > back) {
        return (
          es: 'Desbalance empuje/tirón: Pecho supera a Espalda. Suma 3–4 series semanales de remo o jalón.',
          en: 'Push/pull gap: Chest leads Back. Add 3–4 weekly sets of rows or pulldowns.',
        );
      } else {
        return (
          es: 'Desbalance tirón/empuje: Espalda supera a Pecho. Prioriza presses al inicio de tu sesión.',
          en: 'Pull/push gap: Back leads Chest. Prioritize pressing movements early in your session.',
        );
      }
    }

    final strongest = ranked.first;
    final unrankedCore = ['Pecho', 'Espalda', 'Cuádriceps', 'Hombros', 'Glúteos']
        .where((m) => (byMuscle[m]?.points ?? 0) == 0)
        .toList();
    if (unrankedCore.isNotEmpty) {
      final missing = unrankedCore.first;
      return (
        es: 'Tu fuerte es ${strongest.muscle} (${strongest.formattedRank('es')}), pero $missing aún está sin rango.',
        en: 'Strongest group is ${strongest.muscle} (${strongest.formattedRank('en')}), while $missing is still unranked.',
      );
    }

    final weakest = ranked.last;
    if (strongest.points - weakest.points >= 20) {
      return (
        es: 'Músculo rezagado: ${weakest.muscle} (${weakest.formattedRank('es')}) frente a ${strongest.muscle} (${strongest.formattedRank('es')}).',
        en: 'Lagging group: ${weakest.muscle} (${weakest.formattedRank('en')}) vs ${strongest.muscle} (${strongest.formattedRank('en')}).',
      );
    }
    return (es: null, en: null);
  }
}
