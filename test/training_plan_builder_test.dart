import 'package:fitforge/core/workout/training_plan.dart';
import 'package:fitforge/core/workout/training_plan_builder.dart';
import 'package:fitforge/data/bundled_exercise_catalog.dart';
import 'package:fitforge/models/exercise.dart';
import 'package:fitforge/models/routine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Exercise> catalog;

  setUpAll(() async {
    catalog = await BundledExerciseCatalog.load(locale: 'es');
  });

  List<Routine> build(
    int days,
    TrainingFocus focus,
    TrainingEquipment equipment, {
    Set<GymKit> kits = const {},
    String goal = 'Hipertrofia',
    String experience = 'intermedio',
    int? minutes,
    PlanCardio? cardio,
  }) {
    return TrainingPlanBuilder.build(
      setup: TrainingPlanSetup(
        daysPerWeek: days,
        focus: focus,
        equipment: equipment,
        customKits: kits,
        minutesPerDay: minutes,
        cardio: cardio,
      ),
      catalog: catalog,
      languageCode: 'es',
      fitnessGoal: goal,
      experienceLevel: experience,
    );
  }

  Set<String> ids(Routine routine) => {for (final e in routine.exercises) e.exerciseId};

  test('todos los ejercicios del plan existen en el catálogo', () {
    final catalogIds = {for (final e in catalog) e.id};
    final missing = TrainingPlanBuilder.allExerciseIds.difference(catalogIds);
    expect(missing, isEmpty);
  });

  test('arma una rutina por día en todas las combinaciones', () {
    final problems = <String>[];
    for (var days = 2; days <= 6; days++) {
      for (final focus in TrainingFocus.values) {
        for (final equipment in TrainingEquipment.values) {
          final plan = build(days, focus, equipment);
          if (plan.length != days) problems.add('$days $focus $equipment: ${plan.length} días');
          for (final routine in plan) {
            final count = routine.exercises.length;
            if (count < 4 || count > 5) {
              problems.add('${routine.name} $focus $equipment: $count ejercicios');
            }
            if (ids(routine).length != count) problems.add('${routine.name}: repetidos');
            if (!routine.isFromWeeklyPlan) problems.add('${routine.name}: no es del plan');
          }
        }
      }
    }
    expect(problems, isEmpty);
  });

  test('priorizar brazos no convierte la semana en días de brazos', () {
    final plan = build(4, TrainingFocus.arms, TrainingEquipment.largeGym);
    final names = plan.map((r) => r.name).toList();
    expect(names.where((n) => n.contains('Tren inferior')), hasLength(2));
    final upper = plan.where((r) => r.name.contains('Tren superior'));
    for (final routine in upper) {
      final armSets = routine.exercises
          .where((e) => e.exerciseId.startsWith('ff_biceps') || e.exerciseId.startsWith('ff_triceps'))
          .fold<int>(0, (sum, e) => sum + e.targetSets);
      expect(armSets, greaterThanOrEqualTo(8), reason: routine.name);
    }
  });

  test('sin equipo solo usa peso corporal', () {
    final byId = {for (final e in catalog) e.id: e};
    final plan = build(3, TrainingFocus.fullBody, TrainingEquipment.noEquipment);
    for (final routine in plan) {
      for (final item in routine.exercises) {
        expect(byId[item.exerciseId]!.weightOptional, isTrue, reason: item.exerciseName);
      }
    }
  });

  test('gym grande arranca con los básicos más comunes', () {
    final plan = build(4, TrainingFocus.fullBody, TrainingEquipment.largeGym);
    expect(plan.first.exercises.first.exerciseId, 'ff_chest_barbell_bench_press');
    expect(plan[1].exercises.first.exerciseId, 'ff_legs_back_squat');
  });

  test('tren inferior con 3 días hace dos días de pierna', () {
    final plan = build(3, TrainingFocus.lowerBody, TrainingEquipment.largeGym);
    expect(plan.where((r) => r.name.contains('Tren inferior')), hasLength(2));
    expect(plan.where((r) => r.name.contains('Tren superior')), hasLength(1));
  });

  test('core suma abdomen en cada sesión', () {
    final plan = build(4, TrainingFocus.core, TrainingEquipment.largeGym);
    for (final routine in plan) {
      final core = routine.exercises.where((e) => e.exerciseId.startsWith('ff_abs'));
      expect(core.length, greaterThanOrEqualTo(2), reason: routine.name);
      expect(routine.exercises.last.exerciseId, startsWith('ff_abs'));
    }
  });

  test('fuerza usa menos repeticiones en los básicos', () {
    final plan = build(4, TrainingFocus.fullBody, TrainingEquipment.largeGym, goal: 'Fuerza');
    final bench = plan.first.exercises.first;
    expect(bench.targetReps, 6);
    expect(bench.targetSetDetails.where((set) => !set.isWarmup).length, lessThanOrEqualTo(4));
    expect(bench.targetSets, lessThanOrEqualTo(4));
  });

  test('2 horas deja el día más largo que 1 hora', () {
    final short = build(4, TrainingFocus.fullBody, TrainingEquipment.largeGym, minutes: 60);
    final long = build(4, TrainingFocus.fullBody, TrainingEquipment.largeGym, minutes: 120);
    for (var i = 0; i < short.length; i++) {
      expect(long[i].exercises.length, greaterThan(short[i].exercises.length), reason: long[i].name);
      expect(short[i].exercises.length, lessThanOrEqualTo(5));
      expect(long[i].exercises.length, lessThanOrEqualTo(9));
      expect(short[i].exercises.first.targetSets, lessThanOrEqualTo(4));
      expect(long[i].exercises.first.targetSets, lessThanOrEqualTo(4));
    }
  });

  test('el cardio queda al final con su duración', () {
    final hour = build(
      3,
      TrainingFocus.fullBody,
      TrainingEquipment.largeGym,
      minutes: 60,
      cardio: PlanCardio.treadmill,
    );
    final two = build(
      3,
      TrainingFocus.glutes,
      TrainingEquipment.homeDumbbells,
      minutes: 120,
      cardio: PlanCardio.stairs,
    );
    for (final routine in hour) {
      expect(routine.exercises.last.exerciseId, 'ff_cardio_treadmill');
      expect(routine.exercises.last.targetDurationSeconds, 15 * 60);
    }
    for (final routine in two) {
      expect(routine.exercises.last.exerciseId, 'ff_cardio_stair_climber');
      expect(routine.exercises.last.targetDurationSeconds, 25 * 60);
      expect(routine.exercises.last.loggingType.name, 'cardio');
    }
    final names = {
      for (final option in PlanCardio.choices.where((c) => c != PlanCardio.none))
        build(2, TrainingFocus.chest, TrainingEquipment.smallGym, cardio: option).first.exercises.last.exerciseId,
    };
    expect(names, {
      'ff_cardio_treadmill',
      'ff_cardio_stair_climber',
      'ff_cardio_elliptical_trainer',
      'ff_cardio_stationary_bike',
    });
  });

  test('un músculo concreto abre la rutina y el resto sigue con compuestos', () {
    final chest = build(4, TrainingFocus.chest, TrainingEquipment.largeGym, minutes: 60);
    final upper = chest.first.exercises.map((e) => e.exerciseId).toList();
    expect(upper.first, startsWith('ff_chest'));
    final later = upper.indexWhere((id) => id.startsWith('ff_back') || id.startsWith('ff_shoulders'));
    expect(later, greaterThan(0));

    final arms = build(4, TrainingFocus.arms, TrainingEquipment.largeGym, minutes: 60);
    expect(
      arms.first.exercises.first.exerciseId,
      anyOf(startsWith('ff_biceps'), startsWith('ff_triceps')),
    );

    final balanced = build(4, TrainingFocus.upperBody, TrainingEquipment.largeGym, minutes: 60);
    expect(balanced.first.exercises.first.exerciseId, 'ff_chest_barbell_bench_press');
  });

  test('hora y media queda entre 1 y 2 horas', () {
    final hour = build(4, TrainingFocus.fullBody, TrainingEquipment.largeGym, minutes: 60);
    final mid = build(4, TrainingFocus.fullBody, TrainingEquipment.largeGym, minutes: 90);
    final two = build(4, TrainingFocus.fullBody, TrainingEquipment.largeGym, minutes: 120);
    for (var i = 0; i < hour.length; i++) {
      expect(mid[i].exercises.length, greaterThan(hour[i].exercises.length), reason: mid[i].name);
      expect(two[i].exercises.length, greaterThan(mid[i].exercises.length), reason: two[i].name);
      expect(hour[i].exercises.length, lessThanOrEqualTo(5));
      expect(mid[i].exercises.length, lessThanOrEqualTo(7));
      expect(two[i].exercises.length, lessThanOrEqualTo(9));
      expect(mid[i].exercises.first.targetSetDetails.where((set) => set.isWarmup), hasLength(1));
    }
    final withCardio = build(
      3,
      TrainingFocus.fullBody,
      TrainingEquipment.largeGym,
      minutes: 90,
      cardio: PlanCardio.bike,
    );
    expect(withCardio.first.exercises.last.targetDurationSeconds, 20 * 60);
  });

  test('el primer ejercicio lleva aproximaciones sin pasar de 5 series', () {
    final hour = build(3, TrainingFocus.fullBody, TrainingEquipment.largeGym, minutes: 60);
    final mid = build(3, TrainingFocus.fullBody, TrainingEquipment.largeGym, minutes: 90);
    final two = build(3, TrainingFocus.fullBody, TrainingEquipment.largeGym, minutes: 120);
    final opener = hour.first.exercises.first;
    final midOpener = mid.first.exercises.first;
    final longOpener = two.first.exercises.first;
    expect(opener.targetSetDetails.where((set) => set.isWarmup), hasLength(1));
    expect(midOpener.targetSetDetails.where((set) => set.isWarmup), hasLength(1));
    expect(longOpener.targetSetDetails.where((set) => set.isWarmup), hasLength(1));
    expect(opener.targetSets, lessThanOrEqualTo(4));
    expect(midOpener.targetSets, lessThanOrEqualTo(4));
    expect(longOpener.targetSets, lessThanOrEqualTo(4));
    expect(opener.targetSetDetails.first.isWarmup, isTrue);
    for (final routine in hour) {
      for (final exercise in routine.exercises.skip(1)) {
        expect(exercise.targetSetDetails.where((set) => set.isWarmup), isEmpty);
      }
    }
    for (final routine in [...hour, ...mid, ...two]) {
      for (final exercise in routine.exercises) {
        expect(exercise.targetSets, lessThanOrEqualTo(4));
      }
    }
  });

  test('6 días repetidos llevan letra', () {
    final plan = build(6, TrainingFocus.fullBody, TrainingEquipment.largeGym);
    expect(plan.first.name, 'Día 1 · Empuje A');
    expect(plan[3].name, 'Día 4 · Empuje B');
    expect(ids(plan[0]).first, isNot(ids(plan[3]).first));
  });

  test('usa un ejercicio del catálogo en línea cuando no hay básicos', () {
    final cloud = [
      const Exercise(
        catalogId: 'ext_press_pecho',
        name: 'Press de pecho en máquina',
        muscles: ['Pecho'],
        equipment: ['Máquina'],
      ),
      const Exercise(
        catalogId: 'ext_remo',
        name: 'Remo sentado en polea',
        muscles: ['Bíceps'],
        equipment: ['Polea'],
      ),
      const Exercise(
        catalogId: 'ext_sentadilla',
        name: 'Sentadilla con barra',
        muscles: ['Cuádriceps'],
        equipment: ['Barra'],
      ),
      const Exercise(
        catalogId: 'ext_peso_muerto',
        name: 'Peso muerto rumano con barra',
        muscles: ['Isquios'],
        equipment: ['Barra'],
      ),
      const Exercise(
        catalogId: 'ext_curl',
        name: 'Curl de bíceps con mancuernas',
        muscles: ['Bíceps'],
        equipment: ['Mancuernas'],
      ),
      const Exercise(
        catalogId: 'ext_triceps',
        name: 'Jalón de tríceps en polea',
        muscles: ['Tríceps'],
        equipment: ['Polea'],
      ),
      const Exercise(
        catalogId: 'ext_elevacion',
        name: 'Elevación lateral con mancuernas',
        muscles: ['Hombros'],
        equipment: ['Mancuernas'],
      ),
      const Exercise(
        catalogId: 'ext_crunch',
        name: 'Crunch abdominal',
        muscles: ['Abdominales'],
        equipment: ['Peso corporal'],
        weightOptional: true,
      ),
    ];
    final plan = TrainingPlanBuilder.build(
      setup: const TrainingPlanSetup(
        daysPerWeek: 3,
        focus: TrainingFocus.fullBody,
        equipment: TrainingEquipment.largeGym,
      ),
      catalog: cloud,
      languageCode: 'es',
      fitnessGoal: 'Hipertrofia',
      experienceLevel: 'intermedio',
    );
    final used = {
      for (final routine in plan)
        for (final exercise in routine.exercises) exercise.exerciseId,
    };
    expect(plan, hasLength(3));
    expect(used, isNotEmpty);
    expect(used.every((id) => id.startsWith('ext_')), isTrue);
  });

  test('si el patrón se repite, puede entrar un ejercicio en línea', () {
    final mixed = [
      ...catalog,
      const Exercise(
        catalogId: 'ext_press_pecho_raro',
        name: 'Press de pecho en máquina convergente',
        muscles: ['Pecho'],
        equipment: ['Máquina'],
      ),
    ];
    final plan = TrainingPlanBuilder.build(
      setup: const TrainingPlanSetup(
        daysPerWeek: 6,
        focus: TrainingFocus.fullBody,
        equipment: TrainingEquipment.largeGym,
      ),
      catalog: mixed,
      languageCode: 'es',
    );
    final used = {
      for (final routine in plan)
        for (final exercise in routine.exercises) exercise.exerciseId,
    };
    expect(plan.first.exercises.first.exerciseId, 'ff_chest_barbell_bench_press');
    expect(used.contains('ext_press_pecho_raro'), isTrue);
  });

  test('sin equipo no mete un ejercicio en línea con barra', () {
    final mixed = [
      ...catalog,
      const Exercise(
        catalogId: 'ext_press_barra',
        name: 'Press de banca con barra',
        muscles: ['Pecho'],
        equipment: ['Barra'],
      ),
    ];
    final plan = TrainingPlanBuilder.build(
      setup: const TrainingPlanSetup(
        daysPerWeek: 3,
        focus: TrainingFocus.fullBody,
        equipment: TrainingEquipment.noEquipment,
      ),
      catalog: mixed,
      languageCode: 'es',
    );
    final used = {
      for (final routine in plan)
        for (final exercise in routine.exercises) exercise.exerciseId,
    };
    expect(used.contains('ext_press_barra'), isFalse);
  });

  test('una rutina hecha a mano no cuenta como plan semanal', () {
    expect(Routine.looksLikeWeeklyPlanDescription('Pecho y tríceps'), isFalse);
    expect(
      Routine.looksLikeWeeklyPlanDescription('Plan de 4 días · Prioridad: Cuerpo completo · Gym grande'),
      isTrue,
    );
    final manual = Routine(
      id: 'r',
      userId: 'u',
      name: 'Día 1 · Empuje A',
      description: 'La armé yo',
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    );
    expect(manual.isFromWeeklyPlan, isFalse);
  });
}
