/// Suma las calorías de los ingredientes. Si el plato se pasa de esta comida,
/// baja los gramos. Una porción más chica se queda así: no hace falta gastar
/// el presupuesto del día.
abstract final class PantryRecipeMacros {
  static Map<String, dynamic> tally(
    Map<String, dynamic> recipe, {
    int? targetCalories,
  }) {
    final raw = recipe['ingredients'];
    if (raw is! List || raw.isEmpty) return recipe;

    final portions = <_Portion>[];
    final plainLines = <String>[];
    for (final item in raw) {
      if (item is Map) {
        final name = _text(item['name']);
        final grams = _num(item['grams']);
        final itemKcal = _num(item['kcal'] ?? item['calories_kcal']);
        final counts = itemKcal != null && _counts(itemKcal, grams);
        portions.add(
          _Portion(
            name: name,
            grams: grams ?? 0,
            kcal: counts ? itemKcal : 0,
            protein: counts ? (_num(item['protein_g']) ?? 0) : 0,
            carbs: counts ? (_num(item['carbs_g']) ?? 0) : 0,
            fat: counts ? (_num(item['fat_g']) ?? 0) : 0,
            fiber: counts ? (_num(item['fiber_g']) ?? 0) : 0,
            counts: counts,
            displayGrams: grams,
          ),
        );
      } else {
        final text = item.toString().trim();
        if (text.isNotEmpty) plainLines.add(text);
      }
    }

    final live = portions.where((portion) => portion.counts).toList();
    if (live.isNotEmpty && targetCalories != null && targetCalories > 0) {
      _fit(live, targetCalories);
    }

    final lines = <String>[];
    var kcal = 0.0;
    var protein = 0.0;
    var carbs = 0.0;
    var fat = 0.0;
    var fiber = 0.0;
    for (final portion in portions) {
      final line = _line(portion.name, portion.counts ? portion.grams : portion.displayGrams);
      if (line.isNotEmpty) lines.add(line);
      if (!portion.counts) continue;
      kcal += portion.kcal;
      protein += portion.protein;
      carbs += portion.carbs;
      fat += portion.fat;
      fiber += portion.fiber;
    }
    lines.addAll(plainLines);

    final next = Map<String, dynamic>.from(recipe);
    if (lines.isNotEmpty) next['ingredients'] = lines;
    if (live.isEmpty || kcal <= 0) return next;

    var shownKcal = kcal;
    if (targetCalories == null) {
      final macroCalories = protein * 4 + carbs * 4 + fat * 9;
      if (macroCalories > 0 &&
          (shownKcal - macroCalories).abs() > 40 &&
          (shownKcal - macroCalories).abs() / macroCalories > 0.35) {
        shownKcal = macroCalories;
      }
    }

    next['calories_kcal'] = shownKcal.round();
    next['protein_g'] = protein.round();
    next['carbs_g'] = carbs.round();
    next['fat_g'] = fat.round();
    next['fiber_g'] = fiber.round();
    return next;
  }

  static void _fit(List<_Portion> live, int target) {
    final sum = _sum(live);
    if (sum <= 0 || sum <= target) return;
    final factor = target / sum;
    for (final portion in live) {
      portion.scale(factor);
    }
  }

  static double _sum(List<_Portion> live) =>
      live.fold<double>(0, (sum, portion) => sum + portion.kcal);

  static bool _counts(double kcal, double? grams) {
    if (kcal <= 0) return false;
    if (grams == null || grams <= 0) return kcal < 1500;
    final per100 = kcal * 100 / grams;
    return per100 <= 950;
  }

  static String _line(String name, double? grams) {
    if (name.isEmpty) return '';
    if (grams == null || grams <= 0) return name;
    return '${grams.round()} g $name';
  }

  static String _text(Object? value) => (value ?? '').toString().trim();

  static double? _num(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }
}

class _Portion {
  _Portion({
    required this.name,
    required this.grams,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.counts,
    required this.displayGrams,
  });

  final String name;
  double grams;
  double kcal;
  double protein;
  double carbs;
  double fat;
  double fiber;
  final bool counts;
  final double? displayGrams;

  void scale(double factor) {
    grams *= factor;
    kcal *= factor;
    protein *= factor;
    carbs *= factor;
    fat *= factor;
    fiber *= factor;
  }
}
