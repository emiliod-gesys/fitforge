import '../core/nutrition/barcode_product_review.dart';
import '../models/catalog_food.dart';
import 'supabase_service.dart';

abstract interface class CatalogFoodLookup {
  Future<List<CatalogFood>> search(String query, {int limit = 30});
}

/// Búsqueda en el catálogo regional de alimentos (Supabase).
class CatalogFoodService implements CatalogFoodLookup {
  final _client = SupabaseService.client;

  @override
  Future<List<CatalogFood>> search(String query, {int limit = 30}) async {
    final q = query.trim();
    if (q.length < 2) return const [];

    try {
      final data = await _client.rpc(
        'search_catalog_foods',
        params: {'p_query': q, 'p_limit': limit},
      );
      return (data as List)
          .map((row) =>
              CatalogFood.fromJson(Map<String, dynamic>.from(row as Map)))
          .toList();
    } catch (_) {
      // Catálogo no disponible (offline o migración pendiente): degradar sin romper búsqueda.
      return const [];
    }
  }

  Future<CatalogFood?> lookupBarcode(String barcode) async {
    final keys = BarcodeProductReview.barcodeLookupKeys(barcode);
    if (keys.isEmpty) return null;
    try {
      final data = await _client
          .from('catalog_foods')
          .select()
          .inFilter('barcode', keys)
          .limit(1);
      if (data.isEmpty) return null;
      return CatalogFood.fromJson(Map<String, dynamic>.from(data.first));
    } catch (_) {
      return null;
    }
  }

  Future<CatalogFood> registerBarcode({
    required String barcode,
    required String name,
    required String labelName,
    required String? brand,
    required double caloriesPer100,
    required double proteinPer100,
    required double carbsPer100,
    required double fatPer100,
    required double fiberPer100,
    required String amountUnit,
    required double servingAmount,
    required String servingLabel,
  }) async {
    final data = await _client.rpc(
      'register_catalog_barcode_product',
      params: {
        'p_barcode': barcode,
        'p_name': name,
        'p_label_name': labelName,
        'p_brand': brand,
        'p_calories': caloriesPer100,
        'p_protein': proteinPer100,
        'p_carbs': carbsPer100,
        'p_fat': fatPer100,
        'p_fiber': fiberPer100,
        'p_unit': amountUnit,
        'p_serving_amount': servingAmount,
        'p_serving_label': servingLabel,
      },
    );
    final row = data is List ? data.first : data;
    if (row is! Map) {
      throw StateError('barcode_product_invalid');
    }
    return CatalogFood.fromJson(Map<String, dynamic>.from(row));
  }
}
