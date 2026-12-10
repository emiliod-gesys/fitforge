/// Las calorías del plato son la suma de sus ingredientes, no la meta del día.
abstract final class PantryRecipeMacros {
  static Map<String, dynamic> tally(Map<String, dynamic> recipe) {
    final raw = recipe['ingredients'];
    if (raw is! List || raw.isEmpty) return recipe;

    final lines = <String>[];
    var kcal = 0.0;
    var protein = 0.0;
    var carbs = 0.0;
    var fat = 0.0;
    var fiber = 0.0;
    var counted = 0;

    for (final item in raw) {
      if (item is Map) {
        final name = _text(item['name']);
        final grams = _num(item['grams']);
        final itemKcal = _num(item['kcal'] ?? item['calories_kcal']);
        if (itemKcal != null && _counts(itemKcal, grams)) {
          kcal += itemKcal;
          protein += _num(item['protein_g']) ?? 0;
          carbs += _num(item['carbs_g']) ?? 0;
          fat += _num(item['fat_g']) ?? 0;
          fiber += _num(item['fiber_g']) ?? 0;
          counted++;
        }
        final line = _line(name, grams);
        if (line.isNotEmpty) lines.add(line);
      } else {
        final text = item.toString().trim();
        if (text.isNotEmpty) lines.add(text);
      }
    }

    final next = Map<String, dynamic>.from(recipe);
    if (lines.isNotEmpty) next['ingredients'] = lines;
    if (counted == 0 || kcal <= 0) return next;

    final macroCalories = protein * 4 + carbs * 4 + fat * 9;
    var shownKcal = kcal;
    if (macroCalories > 0 &&
        (shownKcal - macroCalories).abs() > 40 &&
        (shownKcal - macroCalories).abs() / macroCalories > 0.35) {
      shownKcal = macroCalories;
    }

    next['calories_kcal'] = shownKcal.round();
    next['protein_g'] = protein.round();
    next['carbs_g'] = carbs.round();
    next['fat_g'] = fat.round();
    next['fiber_g'] = fiber.round();
    return next;
  }

  static bool _counts(double kcal, double? grams) {
    if (kcal <= 0) return false;
    if (grams == null || grams <= 0) return kcal < 1500;
    final per100 = kcal * 100 / grams;
    return per100 <= 950;
  }

  static String _line(String name, double? grams) {
    if (name.isEmpty) return '';
    if (grams == null || grams <= 0) return name;
    final shown = grams == grams.roundToDouble()
        ? grams.round().toString()
        : grams.toStringAsFixed(1);
    return '$shown g $name';
  }

  static String _text(Object? value) => (value ?? '').toString().trim();

  static double? _num(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }
}
