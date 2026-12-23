import 'package:uuid/uuid.dart';

import '../core/utils/supabase_datetime.dart';
import '../models/food_entry.dart';
import 'food_xp_service.dart';
import 'supabase_service.dart';

class FoodService {
  final _client = SupabaseService.client;
  final _uuid = const Uuid();
  final _foodXp = FoodXpService();

  List<FoodEntry> _entriesFromRows(dynamic data) {
    return (data as List)
        .map((row) {
          try {
            return FoodEntry.fromJson(Map<String, dynamic>.from(row as Map));
          } catch (_) {
            return null;
          }
        })
        .whereType<FoodEntry>()
        .toList();
  }

  Future<List<FoodEntry>> getEntriesForDay(DateTime day, {String? userId}) async {
    final uid = userId ?? SupabaseService.currentUser?.id;
    if (uid == null) return [];

    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));

    final data = await _client
        .from('food_entries')
        .select()
        .eq('user_id', uid)
        .gte('logged_at', start.toUtc().toIso8601String())
        .lt('logged_at', end.toUtc().toIso8601String())
        .order('logged_at', ascending: true);

    return _entriesFromRows(data);
  }

  Future<List<FoodEntry>> getEntriesSince(DateTime startInclusive, {String? userId}) async {
    final uid = userId ?? SupabaseService.currentUser?.id;
    if (uid == null) return [];

    final data = await _client
        .from('food_entries')
        .select()
        .eq('user_id', uid)
        .gte('logged_at', startInclusive.toUtc().toIso8601String())
        .order('logged_at', ascending: true);

    return _entriesFromRows(data);
  }

  Future<List<FoodEntry>> getRecentEntries({int limit = 20}) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return [];

    final data = await _client
        .from('food_entries')
        .select()
        .eq('user_id', userId)
        .order('logged_at', ascending: false)
        .limit(limit);

    return _entriesFromRows(data);
  }

  /// Alimentos únicos registrados antes (para pestaña Search).
  Future<List<FoodEntry>> getDistinctRecentFoods({
    String? query,
    int limit = 30,
  }) async {
    final recent = await getRecentEntries(limit: 120);
    final seen = <String>{};
    final result = <FoodEntry>[];
    final q = query?.trim().toLowerCase();

    for (final entry in recent) {
      final key = '${entry.name.toLowerCase()}|${entry.brand?.toLowerCase() ?? ''}';
      if (seen.contains(key)) continue;

      if (q != null && q.isNotEmpty) {
        final haystack = '${entry.name} ${entry.brand ?? ''}'.toLowerCase();
        if (!haystack.contains(q)) continue;
      }

      seen.add(key);
      result.add(entry);
      if (result.length >= limit) break;
    }

    return result;
  }

  Future<FoodEntry> addEntry({
    required MealType mealType,
    required String name,
    required int caloriesKcal,
    required double proteinG,
    required double carbsG,
    required double fatG,
    double fiberG = 0,
    double? sugarG,
    double? sodiumMg,
    double? saturatedFatG,
    String? brand,
    String? servingDescription,
    FoodEntrySource source = FoodEntrySource.manual,
    String? notes,
    DateTime? loggedAt,
    bool syncXp = true,
  }) async {
    final userId = SupabaseService.currentUser!.id;
    final id = _uuid.v4();
    final at = loggedAt ?? SupabaseDateTime.nowUtc;

    final entry = FoodEntry(
      id: id,
      userId: userId,
      loggedAt: at,
      mealType: mealType,
      name: name,
      brand: brand,
      caloriesKcal: caloriesKcal,
      proteinG: proteinG,
      carbsG: carbsG,
      fatG: fatG,
      fiberG: fiberG,
      sugarG: sugarG,
      sodiumMg: sodiumMg,
      saturatedFatG: saturatedFatG,
      servingDescription: servingDescription,
      source: source,
      notes: notes,
    );

    final payload = {
      'id': id,
      'user_id': userId,
      ...entry.toInsertJson(),
    };

    await _client.from('food_entries').insert(payload);
    if (syncXp) await _foodXp.syncForInstant(at);

    return entry;
  }

  /// Copia todas las comidas registradas del día anterior hacia [targetDay].
  Future<int> copyPreviousDayMeals(DateTime targetDay) async {
    final previousDay = DateTime(targetDay.year, targetDay.month, targetDay.day)
        .subtract(const Duration(days: 1));
    final prevEntries = await getEntriesForDay(previousDay);
    if (prevEntries.isEmpty) return 0;

    final loggedAt = DateTime(
      targetDay.year,
      targetDay.month,
      targetDay.day,
      12,
    ).toUtc();

    for (final item in prevEntries) {
      await addEntry(
        mealType: item.mealType,
        name: item.name,
        brand: item.brand,
        caloriesKcal: item.caloriesKcal,
        proteinG: item.proteinG,
        carbsG: item.carbsG,
        fatG: item.fatG,
        fiberG: item.fiberG,
        sugarG: item.sugarG,
        sodiumMg: item.sodiumMg,
        saturatedFatG: item.saturatedFatG,
        servingDescription: item.servingDescription,
        source: item.source,
        loggedAt: loggedAt,
        syncXp: false,
      );
    }
    await _foodXp.syncForInstant(loggedAt);
    return prevEntries.length;
  }

  /// Guarda un plato o receta frecuente en la nube (`user_saved_meals`).
  Future<void> saveCloudMeal(
    FoodNutritionEstimate estimate, {
    required String name,
  }) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;
    await _client.from('user_saved_meals').insert({
      'user_id': userId,
      'name': name,
      'servings': 1,
      'calories_kcal': estimate.caloriesKcal,
      'protein_g': estimate.proteinG,
      'carbs_g': estimate.carbsG,
      'fat_g': estimate.fatG,
      'fiber_g': estimate.fiberG,
      'serving_description': estimate.servingDescription,
      'ingredients': estimate.ingredientPortions.map((p) => p.toJson()).toList(),
    });
  }

  Future<void> deleteEntry(String id) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;

    final existing = await _client
        .from('food_entries')
        .select('logged_at')
        .eq('id', id)
        .eq('user_id', userId)
        .maybeSingle();

    await _client.from('food_entries').delete().eq('id', id).eq('user_id', userId);

    final loggedAt = existing?['logged_at'] as String?;
    if (loggedAt != null) {
      await _foodXp.syncForInstant(SupabaseDateTime.parse(loggedAt));
    }
  }
}
