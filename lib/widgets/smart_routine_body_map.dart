import 'package:flutter/material.dart';
import 'package:flutter_body_heatmap/flutter_body_heatmap.dart';

/// Qué nombres rodean cada vista y qué músculo del maniquí encienden.
abstract final class SmartRoutineBodyMap {
  static const frontLeft = <String>[
    'pecho',
    'pecho_superior',
    'pecho_inferior',
    'abdominales',
    'aductores',
  ];

  static const frontRight = <String>[
    'deltoides_anterior',
    'deltoides_lateral',
    'biceps',
    'antebrazos',
    'cuadriceps',
  ];

  static const backLeft = <String>[
    'dorsales',
    'espalda_alta',
    'gluteos',
    'gluteo_medio',
  ];

  static const backRight = <String>[
    'deltoides_posterior',
    'triceps',
    'isquios',
    'pantorrillas',
  ];

  static const _frontTap = <Muscle, List<String>>{
    Muscle.chest: ['pecho', 'pecho_superior', 'pecho_inferior'],
    Muscle.abs: ['abdominales'],
    Muscle.obliques: ['abdominales'],
    Muscle.adductors: ['aductores'],
    Muscle.deltoids: ['deltoides_anterior', 'deltoides_lateral'],
    Muscle.biceps: ['biceps'],
    Muscle.forearm: ['antebrazos'],
    Muscle.quadriceps: ['cuadriceps'],
    Muscle.tibialis: ['pantorrillas'],
    Muscle.calves: ['pantorrillas'],
    Muscle.triceps: ['triceps'],
  };

  static const _backTap = <Muscle, List<String>>{
    Muscle.upperBack: ['dorsales', 'espalda_alta'],
    Muscle.lowerBack: ['dorsales'],
    Muscle.trapezius: ['espalda_alta'],
    Muscle.deltoids: ['deltoides_posterior'],
    Muscle.triceps: ['triceps'],
    Muscle.gluteal: ['gluteos', 'gluteo_medio'],
    Muscle.hamstring: ['isquios'],
    Muscle.calves: ['pantorrillas'],
    Muscle.forearm: ['antebrazos'],
    Muscle.adductors: ['aductores'],
  };

  static const _highlight = <String, List<Muscle>>{
    'pecho': [Muscle.chest],
    'pecho_superior': [Muscle.chest],
    'pecho_inferior': [Muscle.chest],
    'abdominales': [Muscle.abs, Muscle.obliques],
    'aductores': [Muscle.adductors],
    'deltoides_anterior': [Muscle.deltoids],
    'deltoides_lateral': [Muscle.deltoids],
    'deltoides_posterior': [Muscle.deltoids],
    'biceps': [Muscle.biceps],
    'antebrazos': [Muscle.forearm],
    'cuadriceps': [Muscle.quadriceps],
    'dorsales': [Muscle.upperBack],
    'espalda_alta': [Muscle.trapezius, Muscle.upperBack],
    'gluteos': [Muscle.gluteal],
    'gluteo_medio': [Muscle.gluteal],
    'triceps': [Muscle.triceps],
    'isquios': [Muscle.hamstring],
    'pantorrillas': [Muscle.calves, Muscle.tibialis],
  };

  static List<String> get labelIds => [
        ...frontLeft,
        ...frontRight,
        ...backLeft,
        ...backRight,
      ];

  static List<String> tapTargets(Muscle muscle, {required bool back}) {
    return List<String>.from((back ? _backTap : _frontTap)[muscle] ?? const []);
  }

  /// Si ya están todos, los quita. Si falta alguno, los deja todos elegidos.
  static Set<String> applyTap(Set<String> selected, List<String> ids) {
    if (ids.isEmpty) return selected;
    final next = {...selected};
    if (ids.every(next.contains)) {
      next.removeAll(ids);
    } else {
      next.addAll(ids);
    }
    return next;
  }

  static Map<Muscle, MuscleData> heatmap(Set<String> selected, Color color) {
    final data = <Muscle, MuscleData>{};
    for (final id in selected) {
      for (final muscle in _highlight[id] ?? const <Muscle>[]) {
        data[muscle] = MuscleData(intensity: 1, color: color);
      }
    }
    return data;
  }
}
