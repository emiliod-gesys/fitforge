import '../core/nutrition/barcode_product_review.dart';
import '../models/catalog_food.dart';
import '../models/profile.dart';
import 'catalog_food_service.dart';

const barcodeLabelPrompt = '''
Lee únicamente la tabla nutricional de esta foto. No inventes cifras.
Si la imagen no es una tabla nutricional, está cortada, borrosa o no se leen las calorías, pon readable en false.
Responde SOLO JSON válido.
basis:
- per_100g si los números son por 100 g
- per_100ml si son por 100 ml
- per_serving si son de una porción y puedes leer su tamaño
- unknown si no queda claro
unit es g o ml.
serving_amount es el tamaño de la porción en g o ml si se lee; si no, null.
calories_kcal, protein_g, carbs_g, fat_g y fiber_g son los números impresos para esa base. fiber_g puede ser null.
JSON:
{"readable": true, "basis": "per_100g", "unit": "g", "serving_amount": null, "calories_kcal": 0, "protein_g": 0, "carbs_g": 0, "fat_g": 0, "fiber_g": 0}
''';

const barcodeFrontPrompt = '''
Lee el nombre comercial impreso en el frente de este empaque. Ignora slogans, peso neto y la tabla nutricional.
Si no se distingue un nombre de producto, pon readable en false.
name es el nombre principal, corto, como aparece en el empaque.
brand es la marca si se lee; si no, null.
Responde SOLO JSON válido.
{"readable": true, "name": "", "brand": null}
''';

class BarcodeProductException implements Exception {
  final BarcodeProductRejection rejection;

  const BarcodeProductException(this.rejection);
}

typedef BarcodeVision = Future<String?> Function({
  required List<int> imageBytes,
  required String prompt,
  UserProfile? profile,
});

class BarcodeProductService {
  BarcodeProductService({
    required this.catalog,
    required this.vision,
  });

  final CatalogFoodService catalog;
  final BarcodeVision vision;

  Future<CatalogFood> register({
    required String barcode,
    required List<int> nutritionPhoto,
    required List<int> frontPhoto,
    UserProfile? profile,
  }) async {
    final labelRaw = await vision(
      imageBytes: nutritionPhoto,
      prompt: barcodeLabelPrompt,
      profile: profile,
    );
    final frontRaw = await vision(
      imageBytes: frontPhoto,
      prompt: barcodeFrontPrompt,
      profile: profile,
    );
    final label = labelRaw == null
        ? const NutritionLabelRead.unreadable()
        : BarcodeProductReview.parseLabel(labelRaw);
    final front = frontRaw == null
        ? const PackageFrontRead.unreadable()
        : BarcodeProductReview.parseFront(frontRaw);
    final rejection = BarcodeProductReview.reject(
      front: front,
      label: label,
    );
    if (rejection != null) throw BarcodeProductException(rejection);

    final name = BarcodeProductReview.chosenName(front)!;
    final nutrition = BarcodeProductReview.nutritionPer100(label)!;
    return catalog.registerBarcode(
      barcode: BarcodeProductReview.canonicalBarcode(barcode),
      name: name,
      labelName: name,
      brand: front.brand,
      caloriesPer100: nutrition.caloriesPer100,
      proteinPer100: nutrition.proteinPer100,
      carbsPer100: nutrition.carbsPer100,
      fatPer100: nutrition.fatPer100,
      fiberPer100: nutrition.fiberPer100,
      amountUnit: nutrition.amountUnit,
      servingAmount: nutrition.servingAmount,
      servingLabel: nutrition.servingLabel(),
    );
  }
}
