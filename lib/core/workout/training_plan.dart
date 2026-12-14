import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Zona o músculo que el plan semanal trabaja con más volumen.
enum TrainingFocus {
  fullBody('full_body'),
  upperBody('upper_body'),
  lowerBody('lower_body'),
  core('core'),
  chest('chest'),
  back('back'),
  shoulders('shoulders'),
  arms('arms'),
  glutes('glutes'),
  legs('legs');

  const TrainingFocus(this.code);
  final String code;

  static const areas = [fullBody, upperBody, lowerBody, core];
  static const muscles = [chest, back, shoulders, arms, glutes, legs];

  static TrainingFocus? fromCode(String? code) {
    for (final focus in values) {
      if (focus.code == code) return focus;
    }
    return null;
  }

  bool get isUpper => switch (this) {
        upperBody || chest || back || shoulders || arms => true,
        _ => false,
      };

  bool get isLower => this == lowerBody || this == glutes || this == legs;

  String label(String languageCode) {
    final en = languageCode == 'en';
    return switch (this) {
      fullBody => en ? 'Full body' : 'Todo el cuerpo',
      upperBody => en ? 'Upper body' : 'Tren superior',
      lowerBody => en ? 'Lower body' : 'Tren inferior',
      core => 'Core',
      chest => en ? 'Chest' : 'Pecho',
      back => en ? 'Back' : 'Espalda',
      shoulders => en ? 'Shoulders' : 'Hombros',
      arms => en ? 'Arms' : 'Brazos',
      glutes => en ? 'Glutes' : 'Glúteos',
      legs => en ? 'Legs' : 'Piernas',
    };
  }

  String description(String languageCode) {
    final en = languageCode == 'en';
    return switch (this) {
      fullBody => en ? 'Balanced volume for every muscle' : 'Volumen parejo para todo el cuerpo',
      upperBody => en ? 'Chest, back, shoulders and arms' : 'Pecho, espalda, hombros y brazos',
      lowerBody => en ? 'Quads, hamstrings, glutes and calves' : 'Cuádriceps, isquios, glúteos y pantorrillas',
      core => en ? 'Abs and obliques every session' : 'Abdomen y oblicuos en cada sesión',
      _ => label(languageCode),
    };
  }
}

/// Material que el usuario puede tener, aparte de su peso corporal.
enum GymKit {
  barbell('barbell'),
  dumbbell('dumbbell'),
  machine('machine'),
  cable('cable'),
  smith('smith'),
  kettlebell('kettlebell'),
  pullUpBar('pull_up_bar');

  const GymKit(this.code);
  final String code;

  static GymKit? fromCode(String? code) {
    for (final kit in values) {
      if (kit.code == code) return kit;
    }
    return null;
  }

  String label(String languageCode) {
    final en = languageCode == 'en';
    return switch (this) {
      barbell => en ? 'Barbell and rack' : 'Barra y rack',
      dumbbell => en ? 'Dumbbells and bench' : 'Mancuernas y banco',
      machine => en ? 'Machines' : 'Máquinas',
      cable => en ? 'Cables' : 'Poleas',
      smith => 'Smith',
      kettlebell => 'Kettlebell',
      pullUpBar => en ? 'Pull-up / dip bar' : 'Barra de dominadas y fondos',
    };
  }
}

enum TrainingEquipment {
  largeGym('large_gym'),
  smallGym('small_gym'),
  homeDumbbells('home_dumbbells'),
  noEquipment('no_equipment'),
  custom('custom');

  const TrainingEquipment(this.code);
  final String code;

  static TrainingEquipment? fromCode(String? code) {
    for (final equipment in values) {
      if (equipment.code == code) return equipment;
    }
    return null;
  }

  Set<GymKit> get presetKits => switch (this) {
        largeGym => GymKit.values.toSet(),
        smallGym => const {
            GymKit.barbell,
            GymKit.dumbbell,
            GymKit.cable,
            GymKit.kettlebell,
            GymKit.pullUpBar,
          },
        homeDumbbells => const {GymKit.dumbbell},
        noEquipment => const <GymKit>{},
        custom => const <GymKit>{},
      };

  String label(String languageCode) {
    final en = languageCode == 'en';
    return switch (this) {
      largeGym => en ? 'Big gym' : 'Gym grande',
      smallGym => en ? 'Small gym' : 'Gym pequeño',
      homeDumbbells => en ? 'Dumbbells at home' : 'Mancuernas en casa',
      noEquipment => en ? 'No equipment' : 'Sin equipo',
      custom => en ? 'Custom equipment' : 'Equipo personalizado',
    };
  }

  String description(String languageCode) {
    final en = languageCode == 'en';
    return switch (this) {
      largeGym => en
          ? 'Machines, cables, barbells, dumbbells and Smith'
          : 'Máquinas, poleas, barras, mancuernas y Smith',
      smallGym => en
          ? 'Barbell, dumbbells, a cable station and pull-up bar'
          : 'Barra, mancuernas, una polea y barra de dominadas',
      homeDumbbells => en
          ? 'Adjustable dumbbells and a bench'
          : 'Mancuernas y un banco',
      noEquipment => en ? 'Bodyweight only' : 'Solo tu peso corporal',
      custom => en ? 'Pick exactly what you have' : 'Elige exactamente lo que tienes',
    };
  }
}

/// El tiempo solo cambia cuántos ejercicios entran. Ninguno pasa de 4 series.
/// 1 hora: 5. 1 hora y media: 7. 2 horas: 9. El cardio, si lo hay, cuenta.
enum SessionLength {
  oneHour(60, strengthExercises: 5, warmupSets: 1, cardioMinutes: 15),
  ninetyMinutes(90, strengthExercises: 7, warmupSets: 1, cardioMinutes: 20),
  twoHours(120, strengthExercises: 9, warmupSets: 1, cardioMinutes: 25);

  const SessionLength(
    this.minutes, {
    required this.strengthExercises,
    required this.warmupSets,
    required this.cardioMinutes,
  });

  final int minutes;
  final int strengthExercises;
  final int warmupSets;
  final int cardioMinutes;

  static SessionLength? fromMinutes(int? minutes) {
    for (final length in values) {
      if (length.minutes == minutes) return length;
    }
    return null;
  }

  String label(String languageCode) {
    final en = languageCode == 'en';
    return switch (this) {
      oneHour => en ? '1 hour' : '1 hora',
      ninetyMinutes => en ? '1.5 hours' : '1 hora y media',
      twoHours => en ? '2 hours' : '2 horas',
    };
  }
}

/// Cardio opcional, siempre al cierre del día.
enum PlanCardio {
  none('none'),
  treadmill('treadmill'),
  stairs('stairs'),
  elliptical('elliptical'),
  bike('bike');

  const PlanCardio(this.code);
  final String code;

  static const choices = [none, treadmill, stairs, elliptical, bike];

  static PlanCardio? fromCode(String? code) {
    for (final cardio in values) {
      if (cardio.code == code) return cardio;
    }
    return null;
  }

  String? get exerciseId => switch (this) {
        none => null,
        treadmill => 'ff_cardio_treadmill',
        stairs => 'ff_cardio_stair_climber',
        elliptical => 'ff_cardio_elliptical_trainer',
        bike => 'ff_cardio_stationary_bike',
      };

  /// Minutos del cierre: 15, 20 o 25 según la duración del día.
  int minutesFor(SessionLength length) => length.cardioMinutes;

  String label(String languageCode) {
    final en = languageCode == 'en';
    return switch (this) {
      none => en ? 'No cardio' : 'Sin cardio',
      treadmill => en ? 'Treadmill' : 'Caminadora',
      stairs => en ? 'Stair climber' : 'Gradas',
      elliptical => en ? 'Elliptical' : 'Elíptica',
      bike => en ? 'Stationary bike' : 'Bici estática',
    };
  }
}

class TrainingPlanSetup {
  final int daysPerWeek;
  final TrainingFocus focus;
  final TrainingEquipment equipment;
  final Set<GymKit> customKits;
  final int? minutesPerDay;
  final PlanCardio? cardio;

  static const minDays = 2;
  static const maxDays = 6;

  const TrainingPlanSetup({
    required this.daysPerWeek,
    required this.focus,
    required this.equipment,
    this.customKits = const {},
    this.minutesPerDay,
    this.cardio,
  });

  static const defaults = TrainingPlanSetup(
    daysPerWeek: 3,
    focus: TrainingFocus.fullBody,
    equipment: TrainingEquipment.largeGym,
  );

  Set<GymKit> get kits =>
      equipment == TrainingEquipment.custom ? customKits : equipment.presetKits;

  Map<String, dynamic> toJson() => {
        'days': daysPerWeek,
        'focus': focus.code,
        'equipment': equipment.code,
        'kits': [for (final kit in customKits) kit.code],
        if (minutesPerDay != null) 'minutes': minutesPerDay,
        if (cardio != null) 'cardio': cardio!.code,
      };

  static TrainingPlanSetup? fromJson(Map<String, dynamic> json) {
    final days = json['days'];
    final focus = TrainingFocus.fromCode(json['focus'] as String?);
    final equipment = TrainingEquipment.fromCode(json['equipment'] as String?);
    if (days is! int || focus == null || equipment == null) return null;
    final kits = <GymKit>{
      for (final code in (json['kits'] as List? ?? const []))
        if (GymKit.fromCode(code as String?) case final kit?) kit,
    };
    final minutes = json['minutes'];
    return TrainingPlanSetup(
      daysPerWeek: days.clamp(minDays, maxDays),
      focus: focus,
      equipment: equipment,
      customKits: kits,
      minutesPerDay: minutes is int ? SessionLength.fromMinutes(minutes)?.minutes : null,
      cardio: PlanCardio.fromCode(json['cardio'] as String?),
    );
  }
}

/// Recuerda las últimas respuestas para no volver a preguntarlas desde cero.
class TrainingPlanSetupStore {
  static const _prefsKey = 'forgen_training_plan_setup_v1';

  Future<TrainingPlanSetup?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null) return null;
    try {
      return TrainingPlanSetup.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(TrainingPlanSetup setup) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(setup.toJson()));
  }
}
