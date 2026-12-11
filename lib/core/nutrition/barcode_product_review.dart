import 'dart:convert';

/// Revisa un alta de producto por código de barras sin conservar las fotos.
abstract final class BarcodeProductReview {
  static const _stopWords = {
    'de',
    'del',
    'la',
    'las',
    'los',
    'el',
    'y',
    'con',
    'en',
    'para',
    'un',
    'una',
    'the',
    'and',
    'of',
    'with',
  };

  /// Palabras que no pueden quedar como nombre del producto.
  static const blockedWords = [
    'puta',
    'puto',
    'putos',
    'putas',
    'mierda',
    'joder',
    'cono',
    'cabron',
    'cabrona',
    'cabrones',
    'maricon',
    'marica',
    'maricas',
    'pendejo',
    'pendeja',
    'pendejos',
    'verga',
    'vergas',
    'pene',
    'penes',
    'vagina',
    'culero',
    'culera',
    'chingar',
    'chingada',
    'chingado',
    'hijueputa',
    'malparido',
    'malparida',
    'gonorrea',
    'weon',
    'weona',
    'huevon',
    'huevona',
    'pelotudo',
    'pelotuda',
    'fuck',
    'shit',
    'bitch',
    'asshole',
    'cunt',
    'dick',
    'pussy',
    'nigger',
    'nigga',
    'faggot',
    'fag',
    'whore',
    'slut',
  ];

  static const blockedPhrases = [
    'hijo de puta',
    'hijo de perra',
  ];

  static String normalizeName(String input) {
    final lower = input.toLowerCase().trim();
    final buffer = StringBuffer();
    for (final rune in lower.runes) {
      final char = String.fromCharCode(rune);
      buffer.write(switch (char) {
        'á' || 'à' || 'ä' => 'a',
        'é' || 'è' || 'ë' => 'e',
        'í' || 'ì' || 'ï' => 'i',
        'ó' || 'ò' || 'ö' => 'o',
        'ú' || 'ù' || 'ü' => 'u',
        'ñ' => 'n',
        _ => char,
      });
    }
    return buffer
        .toString()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static bool containsProfanity(String input) {
    final padded = ' ${normalizeName(input)} ';
    if (padded.trim().isEmpty) return false;
    for (final phrase in blockedPhrases) {
      if (padded.contains(' $phrase ')) return true;
    }
    for (final word in blockedWords) {
      if (padded.contains(' $word ')) return true;
    }
    return false;
  }

  static List<String> _tokens(String normalized) {
    return normalized
        .split(' ')
        .where((word) => word.length >= 3 && !_stopWords.contains(word))
        .toList();
  }

  /// Nombre que se guarda: el que se lee en el frente, recortado al límite del catálogo.
  static String? chosenName(PackageFrontRead front) {
    if (!front.readable) return null;
    var name = front.name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.length > 80) name = name.substring(0, 80).trim();
    if (name.length < 2) return null;
    return name;
  }

  /// El nombre escrito coincide con el leído en el frente del empaque.
  static bool namesMatch(String userName, String labelName) {
    final user = normalizeName(userName);
    final label = normalizeName(labelName);
    if (user.isEmpty || label.isEmpty) return false;
    if (user == label) return true;
    if (user.length >= 4 && label.contains(user)) return true;
    if (label.length >= 4 && user.contains(label)) return true;

    final userTokens = _tokens(user);
    final labelTokens = _tokens(label);
    if (userTokens.isEmpty || labelTokens.isEmpty) return false;
    final shared = userTokens.where(labelTokens.contains).length;
    final denom = userTokens.length < labelTokens.length
        ? userTokens.length
        : labelTokens.length;
    return shared >= 1 && shared / denom >= 0.5;
  }

  static String canonicalBarcode(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 12) return '0$digits';
    return digits;
  }

  static List<String> barcodeLookupKeys(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return const [];
    final keys = <String>{digits, canonicalBarcode(raw)};
    if (digits.length == 13 && digits.startsWith('0')) {
      keys.add(digits.substring(1));
    }
    return keys.where((key) => key.isNotEmpty).toList();
  }

  static Map<String, dynamic>? decodeJsonObject(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'```json|```'), '').trim();
    final start = cleaned.indexOf('{');
    final end = cleaned.lastIndexOf('}');
    if (start < 0 || end <= start) return null;
    try {
      final decoded = jsonDecode(cleaned.substring(start, end + 1));
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return null;
  }

  static NutritionLabelRead parseLabel(String raw) {
    final json = decodeJsonObject(raw);
    if (json == null) return const NutritionLabelRead.unreadable();
    return NutritionLabelRead.fromJson(json);
  }

  static PackageFrontRead parseFront(String raw) {
    final json = decodeJsonObject(raw);
    if (json == null) return const PackageFrontRead.unreadable();
    return PackageFrontRead.fromJson(json);
  }

  static CatalogNutrition? nutritionPer100(NutritionLabelRead label) {
    if (!label.readable || label.kcal == null || label.kcal! <= 0) return null;
    final per100 = label.basis == NutritionBasis.per100ml ||
        label.basis == NutritionBasis.per100g;
    final serving = label.servingAmount;
    late final double factor;
    late final String unit;
    if (per100) {
      factor = 1;
      unit = label.basis == NutritionBasis.per100ml ? 'ml' : 'g';
    } else if (label.basis == NutritionBasis.perServing &&
        serving != null &&
        serving > 0 &&
        serving <= 2000) {
      factor = 100 / serving;
      unit = label.unit == 'ml' ? 'ml' : 'g';
    } else {
      return null;
    }

    final nutrition = CatalogNutrition(
      caloriesPer100: label.kcal! * factor,
      proteinPer100: (label.protein ?? 0) * factor,
      carbsPer100: (label.carbs ?? 0) * factor,
      fatPer100: (label.fat ?? 0) * factor,
      fiberPer100: (label.fiber ?? 0) * factor,
      amountUnit: unit,
      servingAmount:
          serving != null && serving > 0 && serving <= 2000 ? serving : 100,
    );
    if (!nutrition.isPlausible) return null;
    return nutrition;
  }

  static BarcodeProductRejection? reject({
    required PackageFrontRead front,
    required NutritionLabelRead label,
  }) {
    final name = chosenName(front);
    if (name == null) return BarcodeProductRejection.unreadableFront;
    if (containsProfanity(name) ||
        (front.brand != null && containsProfanity(front.brand!))) {
      return BarcodeProductRejection.obscene;
    }
    if (nutritionPer100(label) == null) {
      return BarcodeProductRejection.unreadableLabel;
    }
    return null;
  }
}

enum BarcodeProductRejection {
  invalidName,
  obscene,
  unreadableFront,
  nameMismatch,
  unreadableLabel,
}

enum NutritionBasis { per100g, per100ml, perServing, unknown }

class NutritionLabelRead {
  final bool readable;
  final double? kcal;
  final double? protein;
  final double? carbs;
  final double? fat;
  final double? fiber;
  final NutritionBasis basis;
  final double? servingAmount;
  final String unit;

  const NutritionLabelRead({
    required this.readable,
    this.kcal,
    this.protein,
    this.carbs,
    this.fat,
    this.fiber,
    this.basis = NutritionBasis.unknown,
    this.servingAmount,
    this.unit = 'g',
  });

  const NutritionLabelRead.unreadable()
      : readable = false,
        kcal = null,
        protein = null,
        carbs = null,
        fat = null,
        fiber = null,
        basis = NutritionBasis.unknown,
        servingAmount = null,
        unit = 'g';

  factory NutritionLabelRead.fromJson(Map<String, dynamic> json) {
    final basis = switch ('${json['basis'] ?? ''}'.toLowerCase()) {
      'per_100g' || 'per100g' => NutritionBasis.per100g,
      'per_100ml' || 'per100ml' => NutritionBasis.per100ml,
      'per_serving' || 'perserving' => NutritionBasis.perServing,
      _ => NutritionBasis.unknown,
    };
    final unit = '${json['unit'] ?? 'g'}'.toLowerCase() == 'ml' ? 'ml' : 'g';
    return NutritionLabelRead(
      readable: json['readable'] == true,
      kcal: _num(json['calories_kcal']),
      protein: _num(json['protein_g']),
      carbs: _num(json['carbs_g']),
      fat: _num(json['fat_g']),
      fiber: _num(json['fiber_g']),
      basis: basis,
      servingAmount: _num(json['serving_amount']),
      unit: unit,
    );
  }
}

class PackageFrontRead {
  final bool readable;
  final String name;
  final String? brand;

  const PackageFrontRead({
    required this.readable,
    required this.name,
    this.brand,
  });

  const PackageFrontRead.unreadable()
      : readable = false,
        name = '',
        brand = null;

  factory PackageFrontRead.fromJson(Map<String, dynamic> json) {
    final name = '${json['name'] ?? ''}'.trim();
    final brand = '${json['brand'] ?? ''}'.trim();
    return PackageFrontRead(
      readable: json['readable'] == true && name.isNotEmpty,
      name: name,
      brand: brand.isEmpty ? null : brand,
    );
  }
}

class CatalogNutrition {
  final double caloriesPer100;
  final double proteinPer100;
  final double carbsPer100;
  final double fatPer100;
  final double fiberPer100;
  final String amountUnit;
  final double servingAmount;

  const CatalogNutrition({
    required this.caloriesPer100,
    required this.proteinPer100,
    required this.carbsPer100,
    required this.fatPer100,
    required this.fiberPer100,
    required this.amountUnit,
    required this.servingAmount,
  });

  bool get isPlausible {
    if (caloriesPer100 < 1 || caloriesPer100 > 900) return false;
    for (final value in [
      proteinPer100,
      carbsPer100,
      fatPer100,
      fiberPer100,
    ]) {
      if (value < 0 || value > 100) return false;
    }
    if (servingAmount <= 0 || servingAmount > 2000) return false;
    return amountUnit == 'g' || amountUnit == 'ml';
  }

  String servingLabel() {
    final amount = servingAmount == servingAmount.roundToDouble()
        ? servingAmount.round().toString()
        : servingAmount.toStringAsFixed(1);
    return '$amount $amountUnit';
  }
}

double? _num(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.replaceAll(',', '.'));
  return null;
}
