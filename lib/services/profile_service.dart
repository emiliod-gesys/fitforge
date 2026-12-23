import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';
import '../core/config/ai_secrets.dart';
import '../core/utils/connection_error.dart';
import '../core/utils/player_level.dart';
import '../core/utils/unit_converter.dart';
import '../models/body_metric.dart';
import '../models/nutrition_preferences.dart';
import '../models/profile.dart';
import 'offline/profile_cache_store.dart';
import 'supabase_service.dart';
import 'trial_end_offer_store.dart';

class ProfileService {
  ProfileService({ProfileCacheStore? profileCache})
      : _profileCache = profileCache;

  final _client = SupabaseService.client;
  final _secureStorage = const FlutterSecureStorage();
  final _uuid = const Uuid();
  final ProfileCacheStore? _profileCache;

  static const _openAiKeyStorage = 'openai_api_key';
  static const _geminiKeyStorage = 'gemini_api_key';
  static const _anthropicKeyStorage = 'anthropic_api_key';

  static String _storageKeyFor(AiProvider provider) => switch (provider) {
        AiProvider.openai => _openAiKeyStorage,
        AiProvider.gemini => _geminiKeyStorage,
        AiProvider.anthropic => _anthropicKeyStorage,
        AiProvider.none =>
          throw ArgumentError('AiProvider.none has no storage key'),
      };

  Future<UserProfile?> getProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    try {
      final response = await _client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (response == null) return null;

      final row = Map<String, dynamic>.from(response);
      if (_courtesyHasEnded(row)) {
        final expiredAt =
            DateTime.parse(row['subscription_expires_at'] as String);
        row['subscription_tier'] = SubscriptionTier.free.code;
        row['subscription_source'] = null;
        row['subscription_product_id'] = null;
        row['subscription_expires_at'] = null;
        try {
          await _client.from('profiles').update({
            'subscription_tier': SubscriptionTier.free.code,
            'subscription_source': null,
            'subscription_product_id': null,
            'subscription_expires_at': null,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          }).eq('id', user.id);
          await TrialEndOfferStore.markPending(user.id, expiredAt);
        } catch (_) {}
      }

      final provider = row['ai_provider'] as String?;
      final hasKey = await _hasKeyForProvider(provider);
      await _profileCache?.save(user.id, row, hasAiKey: hasKey);
      return UserProfile.fromJson(row, hasAiKey: hasKey);
    } catch (e) {
      final cache = _profileCache;
      if (cache != null && isConnectionError(e)) {
        return cache.load(user.id);
      }
      rethrow;
    }
  }

  bool _courtesyHasEnded(Map<String, dynamic> row) {
    if (row['subscription_source'] != SubscriptionSource.courtesy.code) {
      return false;
    }
    final raw = row['subscription_expires_at'];
    if (raw is! String || raw.isEmpty) return false;
    final expires = DateTime.tryParse(raw);
    if (expires == null) return false;
    return !expires.toUtc().isAfter(DateTime.now().toUtc());
  }

  Future<void> upsertProfile(UserProfile profile) async {
    await _client.from('profiles').upsert({
      'id': profile.id,
      ...profile.toJson(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    final payload = {
      ...data,
      'updated_at': DateTime.now().toIso8601String(),
    };
    // Un borrador a medias no puede borrar el objetivo ni la experiencia.
    if (payload.containsKey('fitness_goal') &&
        payload['fitness_goal'] == null) {
      payload.remove('fitness_goal');
    }
    if (payload.containsKey('experience_level') &&
        payload['experience_level'] == null) {
      payload.remove('experience_level');
    }
    if (data.containsKey('display_name') && data['display_name'] != null) {
      payload['search_name'] = (data['display_name'] as String).toLowerCase();
    }
    final row = await _client
        .from('profiles')
        .update(payload)
        .eq('id', user.id)
        .select()
        .maybeSingle();
    if (row != null) {
      final hasKey = await _hasKeyForProvider(row['ai_provider'] as String?);
      await _profileCache?.save(user.id, row, hasAiKey: hasKey);
    }
  }

  /// Cambia objetivo, experiencia, actividad o presupuesto. El update normal
  /// no puede pisarlos después del onboarding: así una reinstalación o un APK
  /// viejo no los devuelve a los valores por defecto.
  Future<void> setTrainingPreferences({
    String? fitnessGoal,
    bool setFitnessGoal = false,
    String? experienceLevel,
    bool setExperience = false,
    String? activityLevel,
    bool setActivity = false,
    int? calorieAdjustmentPct,
    bool setCalorieAdjustment = false,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    await _client.rpc('set_training_preferences', params: {
      'p_fitness_goal': fitnessGoal,
      'p_set_fitness_goal': setFitnessGoal,
      'p_experience_level': experienceLevel,
      'p_set_experience': setExperience,
      'p_activity_level': activityLevel,
      'p_set_activity': setActivity,
      'p_calorie_adjustment_pct': calorieAdjustmentPct,
      'p_set_calorie_adjustment': setCalorieAdjustment,
    });
    await getProfile();
  }

  /// Fórmula, pasos, trabajo y crédito del entreno. No toca el ajuste adaptativo.
  Future<void> setNutritionPreferences(NutritionPreferences preferences) async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    await _client.rpc('set_nutrition_preferences', params: {
      'p_resting_energy_method': preferences.method.name,
      'p_non_training_steps': preferences.nonTrainingSteps,
      'p_physical_work': preferences.physicalWork.name,
      'p_workout_credit_pct': preferences.workoutCreditPct,
      'p_clear_adaptive': false,
    });
    await getProfile();
  }

  /// Guarda el mantenimiento total confirmado. El servidor pone la fecha y
  /// rechaza un segundo ajuste antes de 7 días.
  Future<void> applyAdaptiveMaintenance(int maintenanceKcal) async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    await _client.rpc('apply_adaptive_maintenance', params: {
      'p_maintenance_kcal': maintenanceKcal,
    });
    await getProfile();
  }

  Future<void> clearAdaptiveMaintenance() async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    await _client.rpc('set_nutrition_preferences', params: {
      'p_resting_energy_method': null,
      'p_non_training_steps': null,
      'p_physical_work': null,
      'p_workout_credit_pct': null,
      'p_clear_adaptive': true,
    });
    await getProfile();
  }

  /// Ata una compra de tienda a esta cuenta. Falso si el token ya es de otra.
  Future<bool> claimStoreEntitlement({
    required String purchaseToken,
    required String productId,
    DateTime? purchasedAt,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) return false;
    final result = await _client.rpc('claim_store_entitlement', params: {
      'p_token': purchaseToken,
      'p_product_id': productId,
      'p_purchased_at': purchasedAt?.toUtc().toIso8601String(),
    });
    return result == true;
  }

  /// Gymrat Pro de cortesía por 7 días, una sola vez, si el plan es gratuito.
  /// Devuelve false cuando la cuenta no puede recibirlo.
  Future<bool> claimOnboardingProTrial() async {
    final user = _client.auth.currentUser;
    if (user == null) return false;
    final result = await _client.rpc('claim_onboarding_pro_trial');
    return result != null;
  }

  /// Entrenamientos terminados en los 7 días previos a [end].
  Future<int> completedWorkoutsInWeekBefore(DateTime end) async {
    final user = _client.auth.currentUser;
    if (user == null) return 0;
    final rows = await _client
        .from('workouts')
        .select('id')
        .eq('user_id', user.id)
        .gte(
          'completed_at',
          end.subtract(const Duration(days: 7)).toUtc().toIso8601String(),
        )
        .lte('completed_at', end.toUtc().toIso8601String());
    return (rows as List).length;
  }

  Future<void> saveApiKey(AiProvider provider, String apiKey) async {
    await _secureStorage.write(key: _storageKeyFor(provider), value: apiKey);
    await updateProfile({'ai_provider': provider.name});
  }

  Future<String?> getApiKey(AiProvider provider) async {
    if (provider == AiProvider.none) return null;

    final stored = await getUserStoredApiKey(provider);
    if (stored != null && stored.isNotEmpty) return stored;

    if (provider == AiProvider.openai) return AiSecrets.openAiDefaultKey;
    return null;
  }

  /// Solo la key guardada por el usuario (no incluye la embebida de respaldo).
  Future<String?> getUserStoredApiKey(AiProvider provider) async {
    if (provider == AiProvider.none) return null;
    return _secureStorage.read(key: _storageKeyFor(provider));
  }

  /// Proveedor efectivo cuando el perfil no tiene uno configurado pero hay key embebida.
  AiProvider resolveAiProvider(UserProfile? profile) {
    final configured = profile?.aiProvider ?? AiProvider.none;
    if (configured != AiProvider.none) return configured;
    return AiSecrets.hasEmbeddedOpenAi ? AiProvider.openai : AiProvider.none;
  }

  Future<bool> hasUsableAiKey(UserProfile? profile) async {
    final provider = resolveAiProvider(profile);
    if (provider == AiProvider.none) return false;
    final key = await getApiKey(provider);
    return key != null && key.isNotEmpty;
  }

  Future<void> deleteApiKey(AiProvider provider) async {
    if (provider == AiProvider.none) return;
    await _secureStorage.delete(key: _storageKeyFor(provider));
  }

  Future<bool> _hasKeyForProvider(String? provider) async {
    final resolved = switch (provider) {
      'openai' => AiProvider.openai,
      'gemini' => AiProvider.gemini,
      'anthropic' => AiProvider.anthropic,
      _ => AiProvider.openai,
    };
    if (provider == null || provider == 'none') {
      return AiSecrets.hasEmbeddedOpenAi;
    }
    return (await getApiKey(resolved))?.isNotEmpty ?? false;
  }

  Future<DateTime?> getLastWeightMeasuredAt() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final measurement = await _client
        .from('body_measurements')
        .select('measured_at')
        .eq('user_id', user.id)
        .eq('type', 'weight')
        .order('measured_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (measurement != null) {
      return DateTime.parse(measurement['measured_at'] as String);
    }

    final profileRow = await _client
        .from('profiles')
        .select('body_weight, updated_at, created_at')
        .eq('id', user.id)
        .maybeSingle();

    if (profileRow?['body_weight'] == null) return null;

    final updatedAt = profileRow!['updated_at'] as String?;
    if (updatedAt != null) return DateTime.parse(updatedAt);

    final createdAt = profileRow['created_at'] as String?;
    if (createdAt != null) return DateTime.parse(createdAt);

    return null;
  }

  Future<DateTime?> getLastBodyFatMeasuredAt() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final measurement = await _client
        .from('body_measurements')
        .select('measured_at')
        .eq('user_id', user.id)
        .eq('type', 'body_fat')
        .order('measured_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (measurement == null) return null;
    return DateTime.parse(measurement['measured_at'] as String);
  }

  Future<Map<String, BodyMetricSnapshot>> getBodyMetricSnapshots() async {
    final user = _client.auth.currentUser;
    if (user == null) return {};
    return getBodyMetricSnapshotsForUser(user.id);
  }

  Future<Map<String, BodyMetricSnapshot>> getBodyMetricSnapshotsForUser(
      String userId) async {
    try {
      final data = await _client
          .from('body_measurements')
          .select()
          .eq('user_id', userId)
          .order('measured_at', ascending: false)
          .limit(500);

      final byType = <String, List<BodyMeasurement>>{};
      for (final row in data as List) {
        final m = BodyMeasurement.fromJson(row as Map<String, dynamic>);
        byType.putIfAbsent(m.type, () => []).add(m);
      }

      final profileRow = await _client
          .from('profiles')
          .select('body_weight')
          .eq('id', userId)
          .maybeSingle();
      final profileWeight = (profileRow?['body_weight'] as num?)?.toDouble();

      return _buildBodyMetricSnapshots(byType, profileWeight);
    } catch (e) {
      if (!isConnectionError(e)) rethrow;
      final profile = userId == _client.auth.currentUser?.id
          ? await getProfile()
          : await _profileCache?.load(userId);
      return _buildBodyMetricSnapshots({}, profile?.bodyWeight);
    }
  }

  Map<String, BodyMetricSnapshot> _buildBodyMetricSnapshots(
    Map<String, List<BodyMeasurement>> byType,
    double? profileWeight,
  ) {
    final snapshots = <String, BodyMetricSnapshot>{};
    for (final def in BodyMetricDefinition.all) {
      if (def.isComputed) {
        snapshots[def.key] = BodyMetricSnapshot(type: def.key);
        continue;
      }

      final entries = byType[def.key];
      if (entries == null || entries.isEmpty) {
        if (def.key == 'weight' && profileWeight != null) {
          snapshots[def.key] = BodyMetricSnapshot(
            type: def.key,
            valueKg: profileWeight,
          );
        } else {
          snapshots[def.key] = BodyMetricSnapshot(type: def.key);
        }
        continue;
      }

      final latest = entries.first;
      final previous = entries.length > 1 ? entries[1] : null;
      final isMass = def.kind == BodyMetricKind.mass;

      snapshots[def.key] = BodyMetricSnapshot(
        type: def.key,
        valueKg: isMass ? latest.value : null,
        rawValue: isMass ? null : latest.value,
        deltaKg:
            isMass && previous != null ? latest.value - previous.value : null,
        deltaRaw:
            !isMass && previous != null ? latest.value - previous.value : null,
        measuredAt: latest.measuredAt,
      );
    }

    return snapshots;
  }

  Future<void> saveBodyMetric({
    required String type,
    required double displayValue,
    required String unitSystem,
    DateTime? measuredAt,
    String? source,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    final def = BodyMetricDefinition.forKey(type);
    if (def == null || def.isComputed) return;

    final storedValue = def.kind == BodyMetricKind.mass
        ? UnitConverter.displayToKg(displayValue, unitSystem)
        : displayValue;
    final storedUnit =
        def.kind == BodyMetricKind.mass ? 'kg' : def.unitLabel(unitSystem);
    final when = measuredAt ?? DateTime.now();

    await _client.from('body_measurements').insert({
      'id': _uuid.v4(),
      'user_id': user.id,
      'type': type,
      'value': storedValue,
      'unit': storedUnit,
      'measured_at': when.toIso8601String(),
    });

    if (type == 'weight') {
      await updateProfile({'body_weight': storedValue});
    }
  }

  Future<void> updateUnitSystem(String unitSystem) async {
    await updateProfile({'unit_system': unitSystem});
  }

  Future<XpAwardResult?> awardWorkoutXp({
    required String workoutId,
    required double totalVolumeKg,
    required int streakWeeks,
    double? runDistanceMeters,
    bool isRunnerRoutine = false,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final workoutRow = await _client
        .from('workouts')
        .select('xp_awarded, user_id')
        .eq('id', workoutId)
        .maybeSingle();

    if (workoutRow == null || workoutRow['user_id'] != user.id) return null;
    if (workoutRow['xp_awarded'] != null) return null;

    final volumeXp = PlayerLevelCalculator.xpFromWorkoutVolume(
      volumeKg: totalVolumeKg,
      streakWeeks: streakWeeks,
    );
    final runXp = runDistanceMeters != null
        ? PlayerLevelCalculator.xpFromRunDistance(
            distanceMeters: runDistanceMeters,
            streakWeeks: streakWeeks,
            isRunnerRoutine: isRunnerRoutine,
          )
        : 0;
    final xpEarned = volumeXp + runXp;
    if (xpEarned <= 0) return null;

    final multiplier = PlayerLevelCalculator.streakMultiplier(streakWeeks);

    final profileRow = await _client
        .from('profiles')
        .select('total_xp')
        .eq('id', user.id)
        .single();

    final previousTotal = (profileRow['total_xp'] as num?)?.toInt() ?? 0;
    final before = PlayerLevelCalculator.fromTotalXp(previousTotal);
    final newTotal = previousTotal + xpEarned;
    final after = PlayerLevelCalculator.fromTotalXp(newTotal);

    await _client.from('profiles').update({
      'total_xp': newTotal,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', user.id);

    await _client
        .from('workouts')
        .update({'xp_awarded': xpEarned}).eq('id', workoutId);

    return XpAwardResult(
      xpEarned: xpEarned,
      streakWeeks: streakWeeks,
      streakMultiplier: multiplier,
      before: before,
      after: after,
    );
  }
}
