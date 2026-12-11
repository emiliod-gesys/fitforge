import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/subscription/plan_upgrade.dart';
import '../../core/subscription/subscription_features.dart';
import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/tutorials/tutorial_catalog.dart';
import '../../core/tutorials/tutorial_targets.dart';
import '../../providers/tutorial_controller.dart';
import '../../core/utils/pantry_meal_budget.dart';
import '../../models/food_entry.dart';
import '../../models/profile.dart';
import '../../providers/app_providers.dart';
import '../../services/supabase_service.dart';
import '../../widgets/ff/ff_ai_thinking_stage.dart';
import '../../widgets/ff/ff_surface.dart';
import '../../widgets/fitforge_app_bar.dart';

enum _PlannerTab { weeklyMenu, pantryChef }

bool mealPlannerEntryLocked(AsyncValue<UserProfile?> profile) {
  if (!profile.hasValue) return false;
  return !(profile.value?.canUseMealPlanner ?? false);
}

Future<void> openMealPlanner(BuildContext context, WidgetRef ref) async {
  UserProfile? profile;
  try {
    profile = await ref.read(profileProvider.future);
  } catch (_) {}
  if (!context.mounted) return;
  if (!(profile?.canUseMealPlanner ?? false)) {
    await PlanUpgrade.openPlan(context);
    return;
  }
  if (!context.mounted) return;
  context.push('/food/planner');
}

const _chefTutorialSteps = {
  TutorialTargets.mealPlannerPantry,
  TutorialTargets.mealPlannerCook,
  TutorialTargets.mealPlannerLogRecipe,
};

class MealPlannerScreen extends ConsumerStatefulWidget {
  const MealPlannerScreen({super.key});

  @override
  ConsumerState<MealPlannerScreen> createState() => _MealPlannerScreenState();
}

class _MealPlannerScreenState extends ConsumerState<MealPlannerScreen> {
  _PlannerTab _tab = _PlannerTab.weeklyMenu;
  final _prefsController = TextEditingController();
  final _pantryController = TextEditingController();
  final Set<String> _checkedShoppingItems = {};
  Map<String, dynamic>? _activePlan;
  String? _activePlanId;
  Map<String, dynamic>? _pantryRecipe;
  final Map<String, Map<String, dynamic>> _recipeCache = {};
  bool _loadingPlan = false;
  bool _loadingRecipe = false;

  @override
  void initState() {
    super.initState();
    unawaited(_openIfAllowed());
  }

  Future<void> _openIfAllowed() async {
    try {
      await ref.read(profileProvider.future);
    } catch (_) {}
    if (!mounted) return;
    final inTutorial = ref.read(tutorialControllerProvider).activeTourId ==
        TutorialCatalog.mealPlanner;
    final profile = ref.read(profileProvider).valueOrNull;
    if (!inTutorial && !(profile?.canUseMealPlanner ?? false)) {
      await PlanUpgrade.openPlan(context);
      if (mounted && context.canPop()) context.pop();
      return;
    }
    await _loadLatestSavedPlan();
  }

  @override
  void dispose() {
    _prefsController.dispose();
    _pantryController.dispose();
    super.dispose();
  }

  Future<void> _loadLatestSavedPlan() async {
    final uid = SupabaseService.currentUser?.id;
    if (uid == null) return;
    try {
      final row = await SupabaseService.client
          .from('meal_plans')
          .select('id, plan_json')
          .eq('user_id', uid)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
      if (row != null && row['plan_json'] is Map && mounted) {
        setState(() {
          _activePlanId = row['id'] as String?;
          _activePlan = Map<String, dynamic>.from(row['plan_json'] as Map);
        });
      }
    } catch (_) {}
  }

  Future<bool> _ensureAiAccess() async {
    final profile = ref.read(profileProvider).valueOrNull;
    if (profile?.canUseMealPlanner ?? false) return true;
    if (mounted) await PlanUpgrade.openPlan(context);
    return false;
  }

  Future<void> _generateWeeklyPlan() async {
    if (_loadingPlan) return;
    final lang = Localizations.localeOf(context).languageCode;
    if (!await _ensureAiAccess()) return;
    if (!mounted) return;

    final summary = ref.read(dailyNutritionProvider).valueOrNull;
    final profile = ref.read(profileProvider).valueOrNull;
    final kcal = summary?.calorieBudget ?? 2200;
    final protein = summary?.targets.proteinG.round() ?? 150;

    setState(() => _loadingPlan = true);
    try {
      final plan = await ref.read(aiCoachServiceProvider).generateMealPlan(
            dailyCalories: kcal,
            dailyProteinG: protein,
            preferences: _prefsController.text.trim(),
            profile: profile,
            languageCode: lang,
          );
      if (plan != null && mounted) {
        setState(() {
          _activePlan = plan;
          _checkedShoppingItems.clear();
        });
        final uid = SupabaseService.currentUser?.id;
        if (uid != null) {
          try {
            final inserted = await SupabaseService.client
                .from('meal_plans')
                .insert({
                  'user_id': uid,
                  'title': '${plan['title'] ?? 'Plan semanal'}',
                  'daily_calories': kcal,
                  'daily_protein_g': protein,
                  'plan_json': plan,
                })
                .select('id')
                .single();
            _activePlanId = inserted['id'] as String?;
          } catch (_) {}
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingPlan = false);
    }
  }

  String _pantryMealLabel(MealType meal, String languageCode) {
    final en = languageCode == 'en';
    return switch (meal) {
      MealType.breakfast => en ? 'breakfast' : 'desayuno',
      MealType.lunch => en ? 'lunch' : 'almuerzo',
      MealType.dinner => en ? 'dinner' : 'cena',
      MealType.snack => 'snack',
    };
  }

  Future<void> _generatePantryRecipe() async {
    final pantry = _pantryController.text.trim();
    if (pantry.isEmpty || _loadingRecipe) return;
    final lang = Localizations.localeOf(context).languageCode;
    if (!await _ensureAiAccess()) return;

    final summary = ref.read(dailyNutritionProvider).valueOrNull;
    final profile = ref.read(profileProvider).valueOrNull;
    final meal = PantryMealBudget.mealAt(DateTime.now().hour);
    final plateKcal = PantryMealBudget.calories(summary: summary, meal: meal);
    final plateProtein = PantryMealBudget.protein(
      dailyProteinG: summary?.targets.proteinG ?? 150,
      calorieBudget: summary?.calorieBudget ?? 1800,
      plateCalories: plateKcal,
    );

    setState(() => _loadingRecipe = true);
    try {
      final recipe =
          await ref.read(aiCoachServiceProvider).generatePantryRecipe(
                ingredientsOnHand: pantry,
                targetCalories: plateKcal,
                targetProteinG: plateProtein,
                profile: profile,
                languageCode: lang,
                mealLabel: _pantryMealLabel(meal, lang),
              );
      if (recipe != null && mounted) {
        setState(() => _pantryRecipe = recipe);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingRecipe = false);
    }
  }

  String _mealCacheKey(Map<String, dynamic> meal) =>
      '${meal['meal_type']}|${meal['name']}|${meal['calories_kcal']}|${meal['protein_g']}';

  Map<String, dynamic>? _recipeFromMeal(Map<String, dynamic> meal) {
    final cached = _recipeCache[_mealCacheKey(meal)];
    if (cached != null) return cached;
    final ingredients = meal['ingredients'];
    if (ingredients is List && ingredients.isNotEmpty) {
      return {
        'ingredients': ingredients,
        'steps': meal['steps'] ?? const [],
        'prep_minutes': meal['prep_minutes'],
      };
    }
    return null;
  }

  Future<void> _persistActivePlan() async {
    final id = _activePlanId;
    final plan = _activePlan;
    if (id == null || plan == null) return;
    try {
      await SupabaseService.client
          .from('meal_plans')
          .update({'plan_json': plan}).eq('id', id);
    } catch (_) {}
  }

  void _rememberRecipe(Map<String, dynamic> meal, Map<String, dynamic> recipe) {
    final key = _mealCacheKey(meal);
    _recipeCache[key] = recipe;
    final days = _activePlan?['days'];
    if (days is List) {
      for (final day in days) {
        if (day is! Map) continue;
        final meals = day['meals'];
        if (meals is! List) continue;
        for (final raw in meals) {
          if (raw is! Map) continue;
          final asMap = raw is Map<String, dynamic>
              ? raw
              : Map<String, dynamic>.from(raw);
          if (_mealCacheKey(asMap) != key) continue;
          raw['ingredients'] = recipe['ingredients'];
          raw['steps'] = recipe['steps'];
          if (recipe['prep_minutes'] != null) {
            raw['prep_minutes'] = recipe['prep_minutes'];
          }
        }
      }
    }
    unawaited(_persistActivePlan());
  }

  Future<void> _openMealRecipe(Map<String, dynamic> meal) async {
    final existing = _recipeFromMeal(meal);
    if (existing == null && !await _ensureAiAccess()) return;
    if (!mounted) return;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final profile = ref.read(profileProvider).valueOrNull;
    final prefs = _prefsController.text.trim();
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.cardElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _MealRecipeSheet(
        meal: meal,
        initialRecipe: existing,
        isEn: isEn,
        preferences: prefs,
        profile: profile,
        onRecipeReady: (recipe) {
          if (!mounted) return;
          setState(() => _rememberRecipe(meal, recipe));
        },
        onLog: () => _logMealItem(meal),
      ),
    );
  }

  Future<void> _logMealItem(Map<String, dynamic> item) async {
    HapticFeedback.mediumImpact();
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final mealType = MealType.fromJson(item['meal_type'] as String?);
    final name = (item['name'] as String?)?.trim() ?? 'Comida del plan';
    final kcal = (item['calories_kcal'] as num?)?.round() ?? 450;
    final protein = (item['protein_g'] as num?)?.toDouble() ?? 30;
    final carbs = (item['carbs_g'] as num?)?.toDouble() ?? 40;
    final fat = (item['fat_g'] as num?)?.toDouble() ?? 12;
    final fiber = (item['fiber_g'] as num?)?.toDouble() ?? 4;
    final serving = item['serving'] as String?;

    await ref.read(foodServiceProvider).addEntry(
          mealType: mealType,
          name: name,
          caloriesKcal: kcal,
          proteinG: protein,
          carbsG: carbs,
          fatG: fat,
          fiberG: fiber,
          servingDescription: serving,
          source: FoodEntrySource.aiText,
        );
    ref.invalidate(dailyNutritionProvider);
    ref.invalidate(foodEntriesProvider);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEn ? 'Logged "$name" today!' : '¡"$name" registrado en tu día!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final accent = context.accentColor;
    final summary = ref.watch(dailyNutritionProvider).valueOrNull;
    final tutorial = ref.watch(tutorialControllerProvider);
    final inTutorial = tutorial.activeTourId == TutorialCatalog.mealPlanner;
    final chefStep = inTutorial &&
        _chefTutorialSteps.contains(tutorial.activeStep?.targetId);
    final tab = inTutorial
        ? (chefStep ? _PlannerTab.pantryChef : _PlannerTab.weeklyMenu)
        : _tab;
    final plan = _activePlan ?? (inTutorial ? _sampleMealPlan(isEn) : null);
    final recipe = _pantryRecipe ??
        (inTutorial && chefStep ? _samplePantryRecipe(isEn) : null);
    final lockedView = !inTutorial &&
        !(ref.watch(profileProvider).valueOrNull?.canUseMealPlanner ?? false);

    return Scaffold(
      appBar: FitForgeAppBar(
        title: isEn ? 'AI Meal Planner & Chef' : 'Menú Semanal y Chef IA',
      ),
      body: PlanFeatureLock(
        locked: lockedView,
        child: IgnorePointer(
          ignoring: lockedView,
          child: ListView(
            padding: AppTokens.pagePaddingWithBottomInset(context),
            children: [
              Container(
                key: TutorialTargets.mealPlannerTabsKey,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _PlannerTabButton(
                        label: isEn
                            ? '7-Day Plan & Grocery'
                            : 'Menú 7 días + Súper',
                        selected: tab == _PlannerTab.weeklyMenu,
                        accent: accent,
                        onTap: () =>
                            setState(() => _tab = _PlannerTab.weeklyMenu),
                      ),
                    ),
                    Expanded(
                      child: _PlannerTabButton(
                        key: TutorialTargets.mealPlannerChefTabKey,
                        label: isEn ? 'Fridge Chef' : 'Chef con mi despensa',
                        selected: tab == _PlannerTab.pantryChef,
                        accent: accent,
                        onTap: () =>
                            setState(() => _tab = _PlannerTab.pantryChef),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (tab == _PlannerTab.weeklyMenu) ...[
                FfSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        key: TutorialTargets.mealPlannerTargetKey,
                        isEn
                            ? 'Target: ${summary?.calorieBudget ?? 2200} kcal · ${summary?.targets.proteinG.round() ?? 150}g protein/day'
                            : 'Meta diaria: ${summary?.calorieBudget ?? 2200} kcal · ${summary?.targets.proteinG.round() ?? 150}g proteína',
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        key: TutorialTargets.mealPlannerPrefsKey,
                        controller: _prefsController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText: isEn
                              ? 'Optional: dislikes, budget, lactose-free, Mexican food...'
                              : 'Opcional: sin lactosa, económico, comida casera, sin pescado...',
                        ),
                      ),
                      const SizedBox(height: 12),
                      KeyedSubtree(
                        key: TutorialTargets.mealPlannerGenerateKey,
                        child: _loadingPlan
                            ? FfAiThinkingStage(
                                compact: true,
                                stages: isEn
                                    ? const [
                                        'Balancing 7 days of protein & calories with GPT-4o...',
                                        'Consolidating your grocery shopping list...',
                                      ]
                                    : const [
                                        'Cuadrando 7 días de calorías y proteína con GPT-4o...',
                                        'Agrupando tu lista de compras del súper...',
                                      ],
                              )
                            : FilledButton.icon(
                                onPressed: _generateWeeklyPlan,
                                icon: const Icon(Icons.auto_awesome_rounded,
                                    size: 18),
                                label: Text(
                                  _activePlan == null
                                      ? (isEn
                                          ? 'Generate 7-Day Plan'
                                          : 'Generar menú de 7 días')
                                      : (isEn
                                          ? 'Regenerate Plan'
                                          : 'Regenerar menú'),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                if (plan != null) ...[
                  const SizedBox(height: 18),
                  _buildPlanDays(context, plan, isEn, accent),
                  const SizedBox(height: 18),
                  _buildShoppingList(context, plan, isEn, accent),
                ],
              ] else ...[
                FfSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        isEn
                            ? 'Tell FORGEN what ingredients you have right now'
                            : 'Escribe qué ingredientes tienes en el refri o alacena',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        key: TutorialTargets.mealPlannerPantryKey,
                        controller: _pantryController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: isEn
                              ? 'e.g. 2 chicken breasts, eggs, tortillas, avocado, Greek yogurt...'
                              : 'Ej. atún, huevos, tortillas de maíz, aguacate, queso panela...',
                        ),
                      ),
                      const SizedBox(height: 12),
                      KeyedSubtree(
                        key: TutorialTargets.mealPlannerCookKey,
                        child: _loadingRecipe
                            ? FfAiThinkingStage(
                                compact: true,
                                stages: isEn
                                    ? const [
                                        'Creating a high-protein recipe from your fridge...'
                                      ]
                                    : const [
                                        'Creando receta alta en proteína con tus ingredientes...'
                                      ],
                              )
                            : FilledButton.icon(
                                onPressed: _generatePantryRecipe,
                                icon: const Icon(Icons.restaurant_menu_rounded,
                                    size: 18),
                                label: Text(
                                  isEn
                                      ? 'Create Recipe Now'
                                      : 'Crear receta macro-amigable',
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                if (recipe != null) ...[
                  const SizedBox(height: 16),
                  _buildPantryRecipeCard(context, recipe, isEn, accent),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlanDays(
    BuildContext context,
    Map<String, dynamic> plan,
    bool isEn,
    Color accent,
  ) {
    final days = (plan['days'] as List?) ?? const [];
    var keyedDay = false;
    var keyedMeal = false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${plan['title'] ?? (isEn ? '7-Day Plan' : 'Menú semanal')}',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 10),
        for (final rawDay in days)
          if (rawDay is Map)
            Padding(
              key: !keyedDay && (keyedDay = true)
                  ? TutorialTargets.mealPlannerDayKey
                  : null,
              padding: const EdgeInsets.only(bottom: 12),
              child: FfSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${rawDay['day_label'] ?? ''}',
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final rawMeal
                        in ((rawDay['meals'] as List?) ?? const []))
                      if (rawMeal is Map)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${rawMeal['name'] ?? ''}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    Text(
                                      '${rawMeal['calories_kcal'] ?? 0} kcal · ${rawMeal['protein_g'] ?? 0}g prot',
                                      style: const TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: TextButton.icon(
                                        key: !keyedMeal
                                            ? TutorialTargets
                                                .mealPlannerRecipeKey
                                            : null,
                                        style: TextButton.styleFrom(
                                          foregroundColor: accent,
                                          visualDensity: VisualDensity.compact,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 0),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        onPressed: () => _openMealRecipe(
                                          rawMeal is Map<String, dynamic>
                                              ? rawMeal
                                              : Map<String, dynamic>.from(
                                                  rawMeal),
                                        ),
                                        icon: const Icon(
                                            Icons.menu_book_outlined,
                                            size: 16),
                                        label: Text(
                                          isEn
                                              ? 'View details'
                                              : 'Ver detalles',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                key: !keyedMeal && (keyedMeal = true)
                                    ? TutorialTargets.mealPlannerLogMealKey
                                    : null,
                                tooltip: isEn ? 'Log today' : 'Registrar hoy',
                                onPressed: () => _logMealItem(
                                  Map<String, dynamic>.from(rawMeal),
                                ),
                                icon: Icon(
                                  Icons.add_circle_outline_rounded,
                                  color: accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  Widget _buildShoppingList(
    BuildContext context,
    Map<String, dynamic> plan,
    bool isEn,
    Color accent,
  ) {
    final groups = (plan['shopping_list'] as List?) ?? const [];
    if (groups.isEmpty) return const SizedBox.shrink();
    return FfSurface(
      key: TutorialTargets.mealPlannerShoppingKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEn ? 'Grocery List' : 'Lista del súper',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          for (final rawGroup in groups)
            if (rawGroup is Map) ...[
              Text(
                '${rawGroup['category'] ?? ''}',
                style: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              for (final item in ((rawGroup['items'] as List?) ?? const []))
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _checkedShoppingItems.contains('$item'),
                  onChanged: (v) {
                    setState(() {
                      if (v == true) {
                        _checkedShoppingItems.add('$item');
                      } else {
                        _checkedShoppingItems.remove('$item');
                      }
                    });
                  },
                  title: Text(
                    '$item',
                    style: TextStyle(
                      fontSize: 13,
                      decoration: _checkedShoppingItems.contains('$item')
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                ),
              const SizedBox(height: 6),
            ],
        ],
      ),
    );
  }

  Widget _buildPantryRecipeCard(
    BuildContext context,
    Map<String, dynamic> recipe,
    bool isEn,
    Color accent,
  ) {
    final ingredients = (recipe['ingredients'] as List?) ?? const [];
    final steps = (recipe['steps'] as List?) ?? const [];
    return FfSurface(
      selected: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${recipe['name'] ?? ''}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            '${recipe['calories_kcal'] ?? 0} kcal · ${recipe['protein_g'] ?? 0}g prot · ${recipe['prep_minutes'] ?? 15} min',
            style: TextStyle(
                color: accent, fontWeight: FontWeight.w700, fontSize: 13),
          ),
          const SizedBox(height: 12),
          for (final ing in ingredients)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('• $ing', style: const TextStyle(fontSize: 13)),
            ),
          if (steps.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (var i = 0; i < steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '${i + 1}. ${steps[i]}',
                  style:
                      const TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
              ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            key: TutorialTargets.mealPlannerLogRecipeKey,
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _logMealItem({
                ...recipe,
                'meal_type': 'lunch',
              }),
              icon: const Icon(Icons.check_rounded),
              label: Text(
                  isEn ? 'Log this meal today' : 'Registrar este plato hoy'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MealRecipeSheet extends ConsumerStatefulWidget {
  final Map<String, dynamic> meal;
  final Map<String, dynamic>? initialRecipe;
  final bool isEn;
  final String preferences;
  final UserProfile? profile;
  final ValueChanged<Map<String, dynamic>> onRecipeReady;
  final Future<void> Function() onLog;

  const _MealRecipeSheet({
    required this.meal,
    required this.initialRecipe,
    required this.isEn,
    required this.preferences,
    required this.profile,
    required this.onRecipeReady,
    required this.onLog,
  });

  @override
  ConsumerState<_MealRecipeSheet> createState() => _MealRecipeSheetState();
}

class _MealRecipeSheetState extends ConsumerState<_MealRecipeSheet> {
  Map<String, dynamic>? _recipe;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _recipe = widget.initialRecipe;
    if (_recipe == null) {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final meal = widget.meal;
      final detail =
          await ref.read(aiCoachServiceProvider).generateMealRecipeDetail(
                mealName: '${meal['name'] ?? ''}',
                caloriesKcal: (meal['calories_kcal'] as num?)?.round() ?? 450,
                proteinG: (meal['protein_g'] as num?)?.round() ?? 30,
                carbsG: (meal['carbs_g'] as num?)?.toDouble(),
                fatG: (meal['fat_g'] as num?)?.toDouble(),
                serving: meal['serving'] as String?,
                preferences: widget.preferences,
                profile: widget.profile,
                languageCode: widget.isEn ? 'en' : 'es',
              );
      if (!mounted) return;
      final ingredients = detail?['ingredients'];
      if (detail == null || ingredients is! List || ingredients.isEmpty) {
        setState(() {
          _error = widget.isEn
              ? 'Could not build the recipe. Try again.'
              : 'No se pudo armar la receta. Inténtalo de nuevo.';
        });
        return;
      }
      setState(() => _recipe = detail);
      widget.onRecipeReady(detail);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.accentColor;
    final meal = widget.meal;
    final isEn = widget.isEn;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final recipe = _recipe;
    final ingredients = (recipe?['ingredients'] as List?) ?? const [];
    final steps = (recipe?['steps'] as List?) ?? const [];
    final prep = recipe?['prep_minutes'];

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.86,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: EdgeInsets.fromLTRB(20, 12, 20, 16 + bottom),
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '${meal['name'] ?? ''}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            _mealMacroLine(meal, isEn, prep),
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isEn
                ? 'Amounts are for the one serving logged with +.'
                : 'Las cantidades son la porción que se registra con +.',
            style: const TextStyle(
                color: AppColors.textMuted, fontSize: 12, height: 1.35),
          ),
          const SizedBox(height: 16),
          if (_loading)
            FfAiThinkingStage(
              compact: true,
              stages: isEn
                  ? const [
                      'Weighing each ingredient to hit these macros...',
                      'Writing the short cooking steps...',
                    ]
                  : const [
                      'Calculando los gramos de cada ingrediente...',
                      'Escribiendo los pasos de preparación...',
                    ],
            )
          else if (_error != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_error!,
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 13)),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _load,
                  child: Text(isEn ? 'Try again' : 'Reintentar'),
                ),
              ],
            )
          else ...[
            Text(
              isEn ? 'Ingredients' : 'Ingredientes',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            const SizedBox(height: 8),
            for (final raw in ingredients)
              _IngredientLine(raw: raw, accent: accent),
            if (steps.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                isEn ? 'How to make it' : 'Cómo prepararlo',
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < steps.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    '${i + 1}. ${_stepText(steps[i])}',
                    style: const TextStyle(fontSize: 13.5, height: 1.35),
                  ),
                ),
            ],
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () async {
              Navigator.of(context).pop();
              await widget.onLog();
            },
            icon: const Icon(Icons.add_rounded, size: 18),
            label:
                Text(isEn ? 'Log this meal today' : 'Registrar este plato hoy'),
          ),
        ],
      ),
    );
  }
}

class _IngredientLine extends StatelessWidget {
  final dynamic raw;
  final Color accent;

  const _IngredientLine({required this.raw, required this.accent});

  @override
  Widget build(BuildContext context) {
    final parsed = _parseIngredient(raw);
    if (parsed.name.isEmpty && parsed.grams == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(
              parsed.grams != null ? '${parsed.grams} g' : '—',
              style: TextStyle(
                color: accent,
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
              ),
            ),
          ),
          Expanded(
            child: Text(
              parsed.name,
              style: const TextStyle(fontSize: 13.5, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

String _mealMacroLine(Map<String, dynamic> meal, bool isEn, dynamic prep) {
  final fatLabel = isEn ? 'fat' : 'grasa';
  final bits = <String>[
    '${meal['calories_kcal'] ?? 0} kcal',
    '${_roundMacro(meal['protein_g'])}g prot',
  ];
  if (meal['carbs_g'] is num) {
    bits.add('${_roundMacro(meal['carbs_g'])}g carb');
  }
  if (meal['fat_g'] is num) {
    bits.add('${_roundMacro(meal['fat_g'])}g $fatLabel');
  }
  if (prep != null) bits.add('$prep min');
  return bits.join(' · ');
}

int _roundMacro(dynamic value) => value is num ? value.round() : 0;

String _stepText(dynamic step) {
  if (step is Map) {
    return '${step['text'] ?? step['step'] ?? step['instruction'] ?? ''}'
        .trim();
  }
  return '$step'.trim();
}

int? _readGrams(dynamic value) {
  if (value is num) return value.round();
  if (value is String) {
    final match = RegExp(r'(\d+(?:[.,]\d+)?)').firstMatch(value);
    if (match == null) return null;
    return double.tryParse(match.group(1)!.replaceAll(',', '.'))?.round();
  }
  return null;
}

({String name, int? grams}) _parseIngredient(dynamic raw) {
  if (raw is Map) {
    final name = '${raw['name'] ?? raw['item'] ?? ''}'.trim();
    final grams = _readGrams(raw['grams'] ?? raw['grams_g'] ?? raw['amount']);
    return (name: name, grams: grams);
  }
  final text = '$raw'.trim();
  final match = RegExp(r'^(\d+(?:[.,]\d+)?)\s*g\b', caseSensitive: false)
      .firstMatch(text);
  if (match != null) {
    final grams =
        double.tryParse(match.group(1)!.replaceAll(',', '.'))?.round();
    final name = text
        .substring(match.end)
        .replaceFirst(RegExp(r'''^[\s·\-]+'''), '')
        .trim();
    return (name: name.isEmpty ? text : name, grams: grams);
  }
  return (name: text, grams: null);
}

Map<String, dynamic> _sampleMealPlan(bool isEn) {
  return {
    'title': isEn ? 'Sample menu' : 'Menú de ejemplo',
    'days': [
      {
        'day_label': isEn ? 'Monday' : 'Lunes',
        'meals': [
          {
            'meal_type': 'breakfast',
            'name': isEn
                ? 'Oats, egg whites and fruit'
                : 'Avena con claras y fruta',
            'calories_kcal': 420,
            'protein_g': 32,
          },
          {
            'meal_type': 'lunch',
            'name':
                isEn ? 'Chicken, rice and salad' : 'Pollo, arroz y ensalada',
            'calories_kcal': 640,
            'protein_g': 48,
          },
        ],
      },
    ],
    'shopping_list': [
      {
        'category': isEn ? 'Protein' : 'Proteína',
        'items': isEn
            ? ['Chicken breast', 'Egg whites']
            : ['Pechuga de pollo', 'Claras de huevo'],
      },
    ],
  };
}

Map<String, dynamic> _samplePantryRecipe(bool isEn) {
  return {
    'name': isEn ? 'Tuna and avocado tostadas' : 'Tostadas de atún y aguacate',
    'calories_kcal': 480,
    'protein_g': 38,
    'prep_minutes': 12,
    'meal_type': 'lunch',
    'ingredients': isEn
        ? ['1 can of tuna', '2 corn tortillas', '1/2 avocado']
        : ['1 lata de atún', '2 tortillas de maíz', '1/2 aguacate'],
    'steps': isEn
        ? ['Mix the tuna.', 'Serve it on the tortillas with the avocado.']
        : ['Mezcla el atún.', 'Sírvelo sobre las tortillas con el aguacate.'],
  };
}

class _PlannerTabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _PlannerTabButton({
    super.key,
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            color: selected ? AppColors.textPrimary : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
