import 'package:fitforge/core/nutrition/barcode_product_review.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('names match the package even with accents and extra words', () {
    expect(
      BarcodeProductReview.namesMatch(
        'Leche descremada Dos Pinos',
        'Leche descremada',
      ),
      isTrue,
    );
    expect(
      BarcodeProductReview.namesMatch('Coca Cola', 'Coca-Cola original'),
      isTrue,
    );
    expect(
      BarcodeProductReview.namesMatch('Yogur griego', 'Galletas de chocolate'),
      isFalse,
    );
  });

  test('obscene names are rejected and ordinary words are not', () {
    expect(BarcodeProductReview.containsProfanity('puto pan'), isTrue);
    expect(BarcodeProductReview.containsProfanity('computadora'), isFalse);
    expect(
        BarcodeProductReview.containsProfanity('Concha de vainilla'), isFalse);
  });

  test('a per-serving label becomes values per 100 g', () {
    const label = NutritionLabelRead(
      readable: true,
      kcal: 150,
      protein: 8,
      carbs: 12,
      fat: 7,
      fiber: 1,
      basis: NutritionBasis.perServing,
      servingAmount: 30,
      unit: 'g',
    );
    final nutrition = BarcodeProductReview.nutritionPer100(label)!;
    expect(nutrition.caloriesPer100, 500);
    expect(nutrition.proteinPer100, closeTo(26.67, 0.01));
    expect(nutrition.servingAmount, 30);
  });

  test('review keeps the name read on the front when the label is readable', () {
    const label = NutritionLabelRead(
      readable: true,
      kcal: 89,
      protein: 3.2,
      carbs: 12,
      fat: 3.3,
      fiber: 0,
      basis: NutritionBasis.per100ml,
      unit: 'ml',
    );
    const front = PackageFrontRead(
      readable: true,
      name: 'Leche entera',
      brand: 'Dos Pinos',
    );
    expect(
      BarcodeProductReview.reject(front: front, label: label),
      isNull,
    );
    expect(BarcodeProductReview.chosenName(front), 'Leche entera');
    expect(
      BarcodeProductReview.reject(
        front: const PackageFrontRead(readable: false, name: ''),
        label: label,
      ),
      BarcodeProductRejection.unreadableFront,
    );
    expect(
      BarcodeProductReview.reject(
        front: const PackageFrontRead(readable: true, name: 'puto pan'),
        label: label,
      ),
      BarcodeProductRejection.obscene,
    );
  });

  test('barcode keys include the EAN-13 form of a 12 digit code', () {
    expect(
      BarcodeProductReview.barcodeLookupKeys('750123456789'),
      contains('0750123456789'),
    );
    expect(
        BarcodeProductReview.canonicalBarcode('750123456789'), '0750123456789');
  });
}
