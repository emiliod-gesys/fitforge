import 'dart:math' as math;

import '../../models/exercise.dart';
import '../../models/routine.dart';
import '../../models/workout.dart';
import 'smart_routine_catalog.dart';
import 'training_plan.dart';

enum _Group {
  chest,
  back,
  shoulders,
  biceps,
  triceps,
  quads,
  hamstrings,
  glutes,
  calves,
  core;

  bool get isUpper => index <= triceps.index;
}

class _Option {
  final String id;

  /// Basta con tener uno. Vacío = peso corporal.
  final Set<GymKit> kits;

  const _Option(this.id, [this.kits = const {}]);
}

/// Un patrón de movimiento con sus ejercicios, del más común al menos común.
enum _Slot {
  chestPress(_Group.chest, compound: true, options: [
    _Option('ff_chest_barbell_bench_press', {GymKit.barbell}),
    _Option('ff_chest_dumbbell_bench_press', {GymKit.dumbbell}),
    _Option('ff_chest_chest_press_machine', {GymKit.machine}),
    _Option('ff_chest_smith_machine_bench_press', {GymKit.smith}),
    _Option('ff_chest_standing_cable_chest_press', {GymKit.cable}),
    _Option('ff_chest_push_up'),
  ]),
  inclinePress(_Group.chest, compound: true, options: [
    _Option('ff_chest_incline_dumbbell_bench_press', {GymKit.dumbbell}),
    _Option('ff_chest_incline_barbell_bench_press', {GymKit.barbell}),
    _Option('ff_chest_incline_chest_press_machine', {GymKit.machine}),
    _Option('ff_chest_smith_machine_incline_bench_press', {GymKit.smith}),
    _Option('ff_chest_decline_push_up'),
  ]),
  chestFly(_Group.chest, options: [
    _Option('ff_chest_pec_deck_fly_machine', {GymKit.machine}),
    _Option('ff_chest_cable_fly', {GymKit.cable}),
    _Option('ff_chest_dumbbell_fly', {GymKit.dumbbell}),
    _Option('ff_chest_low_to_high_cable_fly', {GymKit.cable}),
    _Option('ff_chest_archer_push_up'),
  ]),
  verticalPull(_Group.back, compound: true, options: [
    _Option('ff_back_lat_pulldown_machine', {GymKit.machine}),
    _Option('ff_back_pull_up', {GymKit.pullUpBar}),
    _Option('ff_back_cable_parallel_grip_lat_pulldown', {GymKit.cable}),
    _Option('ff_back_assisted_pull_up_machine', {GymKit.machine}),
    _Option('ff_back_chin_up', {GymKit.pullUpBar}),
    _Option('ff_chest_dumbbell_pullover', {GymKit.dumbbell}),
  ]),
  row(_Group.back, compound: true, options: [
    _Option('ff_back_seated_cable_row', {GymKit.cable}),
    _Option('ff_back_barbell_row', {GymKit.barbell}),
    _Option('ff_back_single_arm_dumbbell_row', {GymKit.dumbbell}),
    _Option('ff_back_seated_row_machine', {GymKit.machine}),
    _Option('ff_back_chest_supported_row_machine', {GymKit.machine}),
    _Option('ff_back_t_bar_row', {GymKit.barbell}),
    _Option('ff_back_chest_supported_dumbbell_row', {GymKit.dumbbell}),
    _Option('ff_back_inverted_row'),
  ]),
  rearDelt(_Group.shoulders, options: [
    _Option('ff_shoulders_face_pull', {GymKit.cable}),
    _Option('ff_shoulders_reverse_pec_deck_machine', {GymKit.machine}),
    _Option('ff_shoulders_rear_delt_dumbbell_fly', {GymKit.dumbbell}),
    _Option('ff_shoulders_cable_rear_delt_fly', {GymKit.cable}),
  ]),
  shoulderPress(_Group.shoulders, compound: true, options: [
    _Option('ff_shoulders_dumbbell_shoulder_press', {GymKit.dumbbell}),
    _Option('ff_shoulders_barbell_overhead_press', {GymKit.barbell}),
    _Option('ff_shoulders_shoulder_press_machine', {GymKit.machine}),
    _Option('ff_shoulders_smith_machine_shoulder_press', {GymKit.smith}),
    _Option('ff_shoulders_arnold_press', {GymKit.dumbbell}),
    _Option('ff_shoulders_pike_push_up'),
  ]),
  lateralRaise(_Group.shoulders, options: [
    _Option('ff_shoulders_dumbbell_lateral_raise', {GymKit.dumbbell}),
    _Option('ff_shoulders_cable_lateral_raise', {GymKit.cable}),
    _Option('ff_shoulders_machine_lateral_raise', {GymKit.machine}),
  ]),
  biceps(_Group.biceps, options: [
    _Option('ff_biceps_dumbbell_curl', {GymKit.dumbbell}),
    _Option('ff_biceps_barbell_curl', {GymKit.barbell}),
    _Option('ff_biceps_ez_bar_curl', {GymKit.barbell}),
    _Option('ff_biceps_cable_curl', {GymKit.cable}),
    _Option('ff_biceps_preacher_curl_machine', {GymKit.machine}),
    _Option('ff_biceps_close_grip_chin_up', {GymKit.pullUpBar}),
    _Option('ff_biceps_bodyweight_biceps_curl'),
  ]),
  hammerCurl(_Group.biceps, options: [
    _Option('ff_biceps_hammer_curl', {GymKit.dumbbell}),
    _Option('ff_biceps_rope_hammer_curl', {GymKit.cable}),
    _Option('ff_biceps_bayesian_cable_curl', {GymKit.cable}),
    _Option('ff_biceps_incline_dumbbell_curl', {GymKit.dumbbell}),
  ]),
  tricepsPushdown(_Group.triceps, options: [
    _Option('ff_triceps_rope_pushdown', {GymKit.cable}),
    _Option('ff_triceps_straight_bar_pushdown', {GymKit.cable}),
    _Option('ff_triceps_close_grip_bench_press', {GymKit.barbell}),
    _Option('ff_triceps_dumbbell_kickback', {GymKit.dumbbell}),
    _Option('ff_triceps_bench_dip'),
  ]),
  tricepsOverhead(_Group.triceps, options: [
    _Option('ff_triceps_overhead_cable_extension', {GymKit.cable}),
    _Option('ff_triceps_ez_bar_skull_crusher', {GymKit.barbell}),
    _Option('ff_triceps_overhead_dumbbell_extension', {GymKit.dumbbell}),
    _Option('ff_triceps_triceps_extension_machine', {GymKit.machine}),
    _Option('ff_triceps_parallel_bar_dip', {GymKit.pullUpBar}),
    _Option('ff_chest_diamond_push_up'),
  ]),
  squat(_Group.quads, compound: true, options: [
    _Option('ff_legs_back_squat', {GymKit.barbell}),
    _Option('ff_legs_hack_squat_machine', {GymKit.machine}),
    _Option('ff_legs_smith_machine_squat', {GymKit.smith}),
    _Option('ff_legs_goblet_squat', {GymKit.dumbbell, GymKit.kettlebell}),
    _Option('ff_legs_front_squat', {GymKit.barbell}),
    _Option('ff_legs_air_squat'),
  ]),
  legPress(_Group.quads, compound: true, options: [
    _Option('ff_legs_leg_press_machine', {GymKit.machine}),
    _Option('ff_legs_plate_loaded_leg_press', {GymKit.machine}),
    _Option('ff_legs_goblet_squat', {GymKit.dumbbell, GymKit.kettlebell}),
    _Option('ff_legs_front_squat', {GymKit.barbell}),
    _Option('ff_legs_dumbbell_sumo_squat', {GymKit.dumbbell}),
    _Option('ff_legs_jump_squat'),
  ]),
  lunge(_Group.quads, compound: true, options: [
    _Option('ff_legs_bulgarian_split_squat', {GymKit.dumbbell}),
    _Option('ff_legs_walking_lunge', {GymKit.dumbbell}),
    _Option('ff_legs_reverse_lunge', {GymKit.dumbbell}),
    _Option('ff_legs_step_up', {GymKit.dumbbell}),
    _Option('ff_glutes_curtsy_lunge'),
  ]),
  legExtension(_Group.quads, options: [
    _Option('ff_legs_leg_extension_machine', {GymKit.machine}),
  ]),
  hinge(_Group.hamstrings, compound: true, options: [
    _Option('ff_legs_romanian_deadlift', {GymKit.barbell}),
    _Option('ff_back_deadlift', {GymKit.barbell}),
    _Option('ff_cf_kettlebell_swing', {GymKit.kettlebell}),
    _Option('ff_glutes_cable_pull_through', {GymKit.cable}),
    _Option('ff_glutes_single_leg_glute_bridge'),
  ]),
  legCurl(_Group.hamstrings, options: [
    _Option('ff_legs_lying_leg_curl_machine', {GymKit.machine}),
    _Option('ff_legs_seated_leg_curl_machine', {GymKit.machine}),
    _Option('ff_legs_standing_leg_curl_machine', {GymKit.machine}),
    _Option('ff_legs_stiff_leg_deadlift', {GymKit.barbell}),
    _Option('ff_glutes_single_leg_glute_bridge'),
  ]),
  hipThrust(_Group.glutes, compound: true, options: [
    _Option('ff_glutes_barbell_hip_thrust', {GymKit.barbell}),
    _Option('ff_glutes_hip_thrust_machine', {GymKit.machine}),
    _Option('ff_glutes_smith_machine_hip_thrust', {GymKit.smith}),
    _Option('ff_glutes_dumbbell_hip_thrust', {GymKit.dumbbell}),
    _Option('ff_glutes_glute_bridge'),
  ]),
  gluteIso(_Group.glutes, options: [
    _Option('ff_glutes_hip_abductor_machine', {GymKit.machine}),
    _Option('ff_glutes_cable_kickback', {GymKit.cable}),
    _Option('ff_glutes_donkey_kick'),
    _Option('ff_glutes_fire_hydrant'),
  ]),
  calves(_Group.calves, options: [
    _Option('ff_calves_standing_calf_raise_machine', {GymKit.machine}),
    _Option('ff_calves_seated_calf_raise_machine', {GymKit.machine}),
    _Option('ff_calves_smith_machine_calf_raise', {GymKit.smith}),
    _Option('ff_calves_dumbbell_standing_calf_raise', {GymKit.dumbbell}),
    _Option('ff_calves_standing_calf_raise'),
  ]),
  abs(_Group.core, options: [
    _Option('ff_abs_cable_crunch', {GymKit.cable}),
    _Option('ff_abs_ab_crunch_machine', {GymKit.machine}),
    _Option('ff_abs_crunch'),
  ]),
  legRaise(_Group.core, options: [
    _Option('ff_abs_hanging_leg_raise', {GymKit.pullUpBar}),
    _Option('ff_abs_captain_s_chair_leg_raise', {GymKit.machine}),
    _Option('ff_abs_lying_leg_raise'),
  ]),
  coreRotation(_Group.core, options: [
    _Option('ff_abs_cable_wood_chop', {GymKit.cable}),
    _Option('ff_abs_russian_twist'),
    _Option('ff_abs_bicycle_crunch'),
  ]),
  coreStability(_Group.core, options: [
    _Option('ff_abs_dead_bug'),
    _Option('ff_abs_plank'),
  ]);

  const _Slot(this.group, {this.compound = false, required this.options});

  final _Group group;
  final bool compound;
  final List<_Option> options;
}

enum _Day {
  fullBodyA([
    _Slot.squat,
    _Slot.chestPress,
    _Slot.row,
    _Slot.lateralRaise,
    _Slot.legCurl,
    _Slot.tricepsPushdown,
    _Slot.abs,
  ]),
  fullBodyB([
    _Slot.hinge,
    _Slot.inclinePress,
    _Slot.verticalPull,
    _Slot.lunge,
    _Slot.rearDelt,
    _Slot.biceps,
    _Slot.legRaise,
  ]),
  fullBodyC([
    _Slot.legPress,
    _Slot.chestPress,
    _Slot.row,
    _Slot.hipThrust,
    _Slot.shoulderPress,
    _Slot.tricepsOverhead,
    _Slot.coreRotation,
  ]),
  upperA([
    _Slot.chestPress,
    _Slot.row,
    _Slot.shoulderPress,
    _Slot.verticalPull,
    _Slot.lateralRaise,
    _Slot.biceps,
    _Slot.tricepsPushdown,
  ]),
  upperB([
    _Slot.inclinePress,
    _Slot.verticalPull,
    _Slot.row,
    _Slot.chestFly,
    _Slot.lateralRaise,
    _Slot.tricepsOverhead,
    _Slot.hammerCurl,
  ]),
  lowerA([
    _Slot.squat,
    _Slot.hinge,
    _Slot.legPress,
    _Slot.legExtension,
    _Slot.legCurl,
    _Slot.calves,
    _Slot.abs,
  ]),
  lowerB([
    _Slot.hinge,
    _Slot.hipThrust,
    _Slot.lunge,
    _Slot.legCurl,
    _Slot.gluteIso,
    _Slot.calves,
    _Slot.legRaise,
  ]),
  push([
    _Slot.chestPress,
    _Slot.inclinePress,
    _Slot.shoulderPress,
    _Slot.lateralRaise,
    _Slot.chestFly,
    _Slot.tricepsPushdown,
    _Slot.tricepsOverhead,
  ]),
  pull([
    _Slot.verticalPull,
    _Slot.row,
    _Slot.row,
    _Slot.rearDelt,
    _Slot.biceps,
    _Slot.hammerCurl,
  ]),
  legs([
    _Slot.squat,
    _Slot.hinge,
    _Slot.legPress,
    _Slot.legCurl,
    _Slot.calves,
    _Slot.abs,
  ]),
  armsShoulders([
    _Slot.shoulderPress,
    _Slot.lateralRaise,
    _Slot.biceps,
    _Slot.tricepsPushdown,
    _Slot.hammerCurl,
    _Slot.tricepsOverhead,
    _Slot.rearDelt,
  ]),
  glutesHamstrings([
    _Slot.hipThrust,
    _Slot.hinge,
    _Slot.lunge,
    _Slot.legCurl,
    _Slot.gluteIso,
    _Slot.coreRotation,
  ]);

  const _Day(this.slots);
  final List<_Slot> slots;

  bool get isFullBody => this == fullBodyA || this == fullBodyB || this == fullBodyC;

  /// Qué extras de la prioridad acepta este día.
  bool accepts(_Group group) {
    if (isFullBody || group == _Group.core) return true;
    return switch (this) {
      upperA || upperB => group.isUpper,
      lowerA || lowerB || legs || glutesHamstrings => !group.isUpper,
      _ => slots.any((slot) => slot.group == group),
    };
  }

  String label(String languageCode) {
    final en = languageCode == 'en';
    return switch (this) {
      fullBodyA => en ? 'Full body A' : 'Cuerpo completo A',
      fullBodyB => en ? 'Full body B' : 'Cuerpo completo B',
      fullBodyC => en ? 'Full body C' : 'Cuerpo completo C',
      upperA => en ? 'Upper body A' : 'Tren superior A',
      upperB => en ? 'Upper body B' : 'Tren superior B',
      lowerA => en ? 'Lower body A' : 'Tren inferior A',
      lowerB => en ? 'Lower body B' : 'Tren inferior B',
      push => en ? 'Push' : 'Empuje',
      pull => en ? 'Pull' : 'Tirón',
      legs => en ? 'Legs' : 'Pierna',
      armsShoulders => en ? 'Arms and shoulders' : 'Brazos y hombros',
      glutesHamstrings => en ? 'Glutes and hamstrings' : 'Glúteo e isquios',
    };
  }
}

/// Arma un plan semanal: una rutina por día de entrenamiento.
///
/// La prioridad suma volumen y ejercicios a esa zona en los días donde
/// encaja, pero el reparto sigue cubriendo todo el cuerpo.
abstract final class TrainingPlanBuilder {
  static const maxSets = 5;

  /// 1 hora: 6 ejercicios. 1 hora y media: 8. 2 horas: 10.
  static int strengthCap(int? minutesPerDay) =>
      (SessionLength.fromMinutes(minutesPerDay) ?? SessionLength.oneHour).strengthExercises;

  static List<Routine> build({
    required TrainingPlanSetup setup,
    required List<Exercise> catalog,
    required String languageCode,
    String? fitnessGoal,
    String? experienceLevel,
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final byId = {for (final exercise in catalog) exercise.id: exercise};
    final kits = setup.kits;
    final prescription = _Prescription.from(fitnessGoal, experienceLevel);
    final length = SessionLength.fromMinutes(setup.minutesPerDay) ?? SessionLength.oneHour;
    final cap = length.strengthExercises;
    final extraCompoundSet = length == SessionLength.twoHours;
    final days = _split(setup.daysPerWeek, setup.focus, kits);
    final slotUses = <_Slot, int>{};
    final dayLabels = _dayLabels(days, languageCode);
    final description = _description(setup, languageCode);

    final routines = <Routine>[];
    for (var d = 0; d < days.length; d++) {
      final slots = _withFocus(days[d], setup.focus, cap);
      final picks = <_Pick>[];
      final usedIds = <String>{};
      final usedFamilies = <String>{};
      for (final planned in slots) {
        final occurrence = slotUses[planned.slot] ?? 0;
        slotUses[planned.slot] = occurrence + 1;
        final exercise = _choose(planned.slot, occurrence, kits, byId, usedIds, usedFamilies);
        if (exercise == null) continue;
        usedIds.add(exercise.id);
        usedFamilies.add(SmartRoutineCatalog.movementKey(exercise.id, exercise.name));
        picks.add(_Pick(planned.slot, exercise, priority: planned.priority));
      }
      if (picks.isEmpty) continue;
      final fitted = _fitPicks(picks, cap);
      final cardio = _cardioExercise(setup, byId);
      final muscles = _muscleLabels(fitted, languageCode);
      if (cardio != null && !muscles.contains('Cardio')) muscles.add('Cardio');

      routines.add(
        Routine(
          id: '',
          userId: '',
          name: '${languageCode == 'en' ? 'Day' : 'Día'} ${d + 1} · ${dayLabels[d]}',
          description: description,
          targetMuscles: muscles,
          exercises: [
            for (var i = 0; i < fitted.length; i++)
              _routineExercise(
                fitted[i],
                i,
                prescription,
                extraCompoundSet: extraCompoundSet,
                warmupSets: length.warmupSets,
                opensSession: i == 0,
              ),
            if (cardio != null) cardio.copyWith(orderIndex: fitted.length),
          ],
          createdAt: timestamp,
          updatedAt: timestamp,
        ),
      );
    }
    return routines;
  }

  /// Ids que usa el plan, para comprobar que existen en el catálogo.
  static Set<String> get allExerciseIds => {
        for (final slot in _Slot.values)
          for (final option in slot.options) option.id,
        for (final cardio in PlanCardio.values)
          if (cardio.exerciseId != null) cardio.exerciseId!,
      };

  static const _loadKits = {
    GymKit.barbell,
    GymKit.dumbbell,
    GymKit.machine,
    GymKit.cable,
    GymKit.smith,
  };

  static List<_Day> _split(int daysPerWeek, TrainingFocus focus, Set<GymKit> kits) {
    final days = daysPerWeek.clamp(TrainingPlanSetup.minDays, TrainingPlanSetup.maxDays);
    // Sin cargas no alcanza para un día entero de empuje o tirón.
    if (!kits.any(_loadKits.contains)) {
      return switch (days) {
        2 => const [_Day.fullBodyA, _Day.fullBodyB],
        3 => const [_Day.fullBodyA, _Day.fullBodyB, _Day.fullBodyC],
        4 => const [_Day.upperA, _Day.lowerA, _Day.upperB, _Day.lowerB],
        5 => const [_Day.upperA, _Day.lowerA, _Day.fullBodyA, _Day.upperB, _Day.lowerB],
        _ => const [
            _Day.upperA,
            _Day.lowerA,
            _Day.fullBodyA,
            _Day.upperB,
            _Day.lowerB,
            _Day.fullBodyB,
          ],
      };
    }
    final upper = focus.isUpper;
    final lower = focus.isLower;
    final armsOrShoulders = focus == TrainingFocus.arms || focus == TrainingFocus.shoulders;
    return switch (days) {
      2 => const [_Day.fullBodyA, _Day.fullBodyB],
      3 when upper => const [_Day.upperA, _Day.lowerA, _Day.upperB],
      3 when lower => const [_Day.lowerA, _Day.upperA, _Day.lowerB],
      3 => const [_Day.fullBodyA, _Day.fullBodyB, _Day.fullBodyC],
      4 => const [_Day.upperA, _Day.lowerA, _Day.upperB, _Day.lowerB],
      5 when upper => [
          _Day.push,
          _Day.pull,
          _Day.legs,
          _Day.upperB,
          armsOrShoulders ? _Day.armsShoulders : _Day.upperA,
        ],
      5 when lower => [
          _Day.lowerA,
          _Day.upperA,
          _Day.lowerB,
          _Day.upperB,
          focus == TrainingFocus.glutes ? _Day.glutesHamstrings : _Day.legs,
        ],
      5 => const [_Day.upperA, _Day.lowerA, _Day.push, _Day.pull, _Day.legs],
      _ when lower => [
          _Day.lowerA,
          _Day.push,
          _Day.pull,
          _Day.lowerB,
          _Day.upperA,
          focus == TrainingFocus.glutes ? _Day.glutesHamstrings : _Day.legs,
        ],
      _ => const [_Day.push, _Day.pull, _Day.legs, _Day.push, _Day.pull, _Day.legs],
    };
  }

  static List<String> _dayLabels(List<_Day> days, String languageCode) {
    final total = <_Day, int>{};
    for (final day in days) {
      total[day] = (total[day] ?? 0) + 1;
    }
    final seen = <_Day, int>{};
    final labels = <String>[];
    for (final day in days) {
      if ((total[day] ?? 0) < 2) {
        labels.add(day.label(languageCode));
        continue;
      }
      final index = seen[day] ?? 0;
      seen[day] = index + 1;
      labels.add('${day.label(languageCode)} ${String.fromCharCode(65 + index)}');
    }
    return labels;
  }

  static Set<_Group> _focusGroups(TrainingFocus focus) => switch (focus) {
        TrainingFocus.fullBody => const {},
        TrainingFocus.upperBody => const {
            _Group.chest,
            _Group.back,
            _Group.shoulders,
            _Group.biceps,
            _Group.triceps,
          },
        TrainingFocus.lowerBody => const {
            _Group.quads,
            _Group.hamstrings,
            _Group.glutes,
            _Group.calves,
          },
        TrainingFocus.core => const {_Group.core},
        TrainingFocus.chest => const {_Group.chest},
        TrainingFocus.back => const {_Group.back},
        TrainingFocus.shoulders => const {_Group.shoulders},
        TrainingFocus.arms => const {_Group.biceps, _Group.triceps},
        TrainingFocus.glutes => const {_Group.glutes},
        TrainingFocus.legs => const {_Group.quads, _Group.hamstrings, _Group.calves},
      };

  static List<_Slot> _focusExtras(TrainingFocus focus) => switch (focus) {
        TrainingFocus.fullBody => const [],
        TrainingFocus.upperBody => const [
            _Slot.chestFly,
            _Slot.lateralRaise,
            _Slot.rearDelt,
            _Slot.hammerCurl,
          ],
        TrainingFocus.lowerBody => const [
            _Slot.legExtension,
            _Slot.hipThrust,
            _Slot.gluteIso,
            _Slot.calves,
          ],
        TrainingFocus.core => const [
            _Slot.abs,
            _Slot.legRaise,
            _Slot.coreRotation,
            _Slot.coreStability,
          ],
        TrainingFocus.chest => const [_Slot.chestFly, _Slot.inclinePress, _Slot.chestPress],
        TrainingFocus.back => const [_Slot.row, _Slot.verticalPull, _Slot.rearDelt],
        TrainingFocus.shoulders => const [
            _Slot.lateralRaise,
            _Slot.rearDelt,
            _Slot.shoulderPress,
          ],
        TrainingFocus.arms => const [
            _Slot.biceps,
            _Slot.tricepsPushdown,
            _Slot.hammerCurl,
            _Slot.tricepsOverhead,
          ],
        TrainingFocus.glutes => const [_Slot.hipThrust, _Slot.gluteIso, _Slot.lunge],
        TrainingFocus.legs => const [_Slot.legExtension, _Slot.legCurl, _Slot.legPress],
      };

  /// Más ejercicios cuando el día pasa de una hora, sin repetir el movimiento.
  static const _lengthFillers = [
    _Slot.chestFly,
    _Slot.inclinePress,
    _Slot.lateralRaise,
    _Slot.rearDelt,
    _Slot.hammerCurl,
    _Slot.tricepsOverhead,
    _Slot.legExtension,
    _Slot.lunge,
    _Slot.hipThrust,
    _Slot.gluteIso,
    _Slot.calves,
    _Slot.legCurl,
    _Slot.coreRotation,
  ];

  /// Suma ejercicios de la prioridad solo donde encajan con el día:
  /// curl en el día de tirón, no en el de pierna.
  static List<_PlannedSlot> _withFocus(_Day day, TrainingFocus focus, int cap) {
    final planned = [for (final slot in day.slots) _PlannedSlot(slot)];
    final groups = _focusGroups(focus);
    final long = cap > 6;
    final wanted = focus == TrainingFocus.core ? (long ? 3 : 2) : (long ? 2 : 1);
    var added = 0;
    if (groups.isNotEmpty) {
      for (final extra in _focusExtras(focus)) {
        if (added >= wanted) break;
        if (!day.accepts(extra.group)) continue;
        if (planned.any((item) => item.slot == extra)) continue;
        planned.add(_PlannedSlot(extra, priority: true));
        added++;
      }
    }
    if (long) {
      for (final extra in _lengthFillers) {
        if (planned.length >= cap) break;
        if (!day.accepts(extra.group)) continue;
        if (planned.any((item) => item.slot == extra)) continue;
        planned.add(_PlannedSlot(extra));
      }
    }

    var bumped = 0;
    for (var i = 0; i < planned.length; i++) {
      if (bumped >= 2) break;
      final item = planned[i];
      if (item.priority || !groups.contains(item.slot.group)) continue;
      planned[i] = _PlannedSlot(item.slot, priority: true);
      bumped++;
    }

    // Compuestos primero y abdomen al final. Si eligió un músculo concreto,
    // ese músculo abre la rutina y, dentro de él, también van primero los compuestos.
    final specific = TrainingFocus.muscles.contains(focus);
    int rank(_PlannedSlot item) {
      final priorityMuscle = specific && groups.contains(item.slot.group);
      if (priorityMuscle) return item.slot.compound ? 0 : 1;
      if (item.slot.group == _Group.core) return 4;
      return item.slot.compound ? 2 : 3;
    }
    final ordered = [...planned]..sort((a, b) => rank(a).compareTo(rank(b)));
    return ordered;
  }

  /// Quita aislamientos hasta que el día quepa. No baja de 4 si ya se pudieron armar.
  static List<_Pick> _fitPicks(List<_Pick> picks, int cap) {
    bool tooMuchCore(_Pick item) =>
        item.slot.group == _Group.core &&
        picks.where((pick) => pick.slot.group == _Group.core).length > 2;
    bool spareCompound(_Pick item) =>
        item.slot.compound && picks.where((pick) => pick.slot.compound).length > 3;

    int? drop(bool Function(_Pick item) allow) {
      for (var i = picks.length - 1; i >= 0; i--) {
        if (allow(picks[i])) return i;
      }
      return null;
    }

    while (picks.length > cap && picks.length > 4) {
      final index = drop((item) =>
              !item.priority && !item.slot.compound && (item.slot.group != _Group.core || tooMuchCore(item))) ??
          drop((item) => !item.slot.compound && (item.slot.group != _Group.core || tooMuchCore(item))) ??
          drop(spareCompound);
      if (index == null) break;
      picks.removeAt(index);
    }
    return picks;
  }

  static Exercise? _choose(
    _Slot slot,
    int occurrence,
    Set<GymKit> kits,
    Map<String, Exercise> byId,
    Set<String> usedIds,
    Set<String> usedFamilies,
  ) {
    final loaded = <Exercise>[];
    final bodyweight = <Exercise>[];
    for (final option in slot.options) {
      final exercise = byId[option.id];
      if (exercise == null) continue;
      if (option.kits.isEmpty) {
        bodyweight.add(exercise);
      } else if (option.kits.any(kits.contains)) {
        loaded.add(exercise);
      }
    }
    // La segunda vez en la semana toma la siguiente opción para variar,
    // sin cambiar un ejercicio con carga por uno de peso corporal.
    final pool = loaded.isNotEmpty ? loaded : bodyweight;
    if (pool.isEmpty) return null;
    final start = occurrence % pool.length;
    final ordered = [
      for (var i = 0; i < pool.length; i++) pool[(start + i) % pool.length],
      if (loaded.isNotEmpty) ...bodyweight,
    ];
    final fresh = ordered.where((exercise) => !usedIds.contains(exercise.id));
    for (final exercise in fresh) {
      if (!usedFamilies.contains(SmartRoutineCatalog.movementKey(exercise.id, exercise.name))) {
        return exercise;
      }
    }
    return fresh.isEmpty ? null : fresh.first;
  }

  static RoutineExercise? _cardioExercise(
    TrainingPlanSetup setup,
    Map<String, Exercise> byId,
  ) {
    final cardio = setup.cardio;
    final id = cardio?.exerciseId;
    final exercise = id == null ? null : byId[id];
    if (cardio == null || cardio == PlanCardio.none || exercise == null) return null;
    final length = SessionLength.fromMinutes(setup.minutesPerDay) ?? SessionLength.oneHour;
    final seconds = cardio.minutesFor(length) * 60;
    return RoutineExercise(
      id: '',
      exerciseId: exercise.id,
      exerciseName: exercise.name,
      orderIndex: 0,
      imageUrl: exercise.imageUrl,
      loggingType: exercise.loggingType,
      targetSets: 1,
      targetReps: 1,
      restSeconds: 0,
      targetDurationSeconds: seconds,
    );
  }

  static RoutineExercise _routineExercise(
    _Pick pick,
    int index,
    _Prescription prescription, {
    required bool extraCompoundSet,
    required int warmupSets,
    required bool opensSession,
  }) {
    final dose = pick.slot.group == _Group.core
        ? prescription.core
        : pick.slot.compound
            ? prescription.compound
            : prescription.accessory;
    final longer = extraCompoundSet && pick.slot.compound ? 1 : 0;
    final warmups = opensSession ? warmupSets : 0;
    final working = math.min(
      maxSets - warmups,
      dose.sets + (pick.priority ? 1 : 0) + longer,
    );
    final work = RoutineSetTarget(reps: dose.reps);
    final warmup = RoutineSetTarget(reps: dose.reps, setType: WorkoutSetType.warmup.code);
    final exercise = pick.exercise;
    return RoutineExercise(
      id: '',
      exerciseId: exercise.id,
      exerciseName: exercise.name,
      orderIndex: index,
      imageUrl: exercise.imageUrl,
      loggingType: exercise.loggingType,
      targetSets: warmups + working,
      targetReps: dose.reps,
      restSeconds: dose.restSeconds,
      targetSetDetails: [
        for (var i = 0; i < warmups; i++) warmup,
        for (var i = 0; i < working; i++) work,
      ],
    );
  }

  static List<String> _muscleLabels(List<_Pick> picks, String languageCode) {
    final en = languageCode == 'en';
    final labels = <String>[];
    for (final pick in picks) {
      final label = switch (pick.slot.group) {
        _Group.chest => en ? 'Chest' : 'Pecho',
        _Group.back => en ? 'Back' : 'Espalda',
        _Group.shoulders => en ? 'Shoulders' : 'Hombros',
        _Group.biceps => en ? 'Biceps' : 'Bíceps',
        _Group.triceps => en ? 'Triceps' : 'Tríceps',
        _Group.quads => en ? 'Quads' : 'Cuádriceps',
        _Group.hamstrings => en ? 'Hamstrings' : 'Isquios',
        _Group.glutes => en ? 'Glutes' : 'Glúteos',
        _Group.calves => en ? 'Calves' : 'Pantorrillas',
        _Group.core => en ? 'Abs' : 'Abdominales',
      };
      if (!labels.contains(label)) labels.add(label);
    }
    return labels;
  }

  static String _description(TrainingPlanSetup setup, String languageCode) {
    final en = languageCode == 'en';
    final days = setup.daysPerWeek;
    final plan = en ? '$days-day plan' : 'Plan de $days días';
    final focus = en
        ? 'Priority: ${setup.focus.label(languageCode)}'
        : 'Prioridad: ${setup.focus.label(languageCode)}';
    final length = SessionLength.fromMinutes(setup.minutesPerDay);
    final time = length == null ? '' : ' · ${length.label(languageCode)}';
    final cardio = setup.cardio;
    final finisher = cardio == null || cardio == PlanCardio.none
        ? ''
        : ' · ${cardio.label(languageCode)}';
    return '$plan · $focus · ${setup.equipment.label(languageCode)}$time$finisher';
  }
}

class _PlannedSlot {
  final _Slot slot;
  final bool priority;

  const _PlannedSlot(this.slot, {this.priority = false});
}

class _Pick {
  final _Slot slot;
  final Exercise exercise;
  final bool priority;

  const _Pick(this.slot, this.exercise, {required this.priority});
}

class _Dose {
  final int sets;
  final int reps;
  final int restSeconds;

  const _Dose(this.sets, this.reps, this.restSeconds);
}

class _Prescription {
  final _Dose compound;
  final _Dose accessory;
  final _Dose core;

  const _Prescription(this.compound, this.accessory, this.core);

  factory _Prescription.from(String? goal, String? experience) {
    final normalized = (goal ?? '').toLowerCase();
    var prescription = switch (normalized) {
      final g when g.contains('fuerza') || g.contains('strength') =>
        const _Prescription(_Dose(4, 6, 150), _Dose(3, 10, 90), _Dose(3, 12, 60)),
      final g when g.contains('hipertrofia') || g.contains('hypertrophy') =>
        const _Prescription(_Dose(3, 8, 120), _Dose(3, 12, 75), _Dose(3, 15, 60)),
      final g when g.contains('grasa') || g.contains('fat') =>
        const _Prescription(_Dose(3, 12, 75), _Dose(3, 15, 60), _Dose(3, 15, 45)),
      final g when g.contains('resistencia') || g.contains('endurance') =>
        const _Prescription(_Dose(3, 15, 60), _Dose(3, 15, 45), _Dose(3, 20, 45)),
      _ => const _Prescription(_Dose(3, 10, 90), _Dose(3, 12, 75), _Dose(3, 15, 60)),
    };
    final level = (experience ?? '').toLowerCase();
    if (level.contains('avanzado') || level.contains('advanced')) {
      final c = prescription.compound;
      prescription = _Prescription(
        _Dose(math.min(TrainingPlanBuilder.maxSets, c.sets + 1), c.reps, c.restSeconds),
        prescription.accessory,
        prescription.core,
      );
    } else if (level.contains('principiante') || level.contains('beginner')) {
      final c = prescription.compound;
      prescription = _Prescription(
        _Dose(math.min(3, c.sets), c.reps, c.restSeconds),
        prescription.accessory,
        prescription.core,
      );
    }
    return prescription;
  }
}
