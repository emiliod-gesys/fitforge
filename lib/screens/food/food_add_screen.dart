import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../core/config/ai_secrets.dart';
import '../../core/subscription/plan_upgrade.dart';
import '../../core/subscription/subscription_features.dart';
import '../../core/utils/food_serving_parser.dart';
import '../../core/utils/quantity_format.dart';
import '../../core/utils/speech_locale_utils.dart';
import '../../core/voice/voice_mic_gate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/tutorials/tutorial_targets.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n_extensions.dart';
import '../../models/catalog_food.dart';
import '../../models/food_entry.dart';
import '../../models/manual_food_template.dart';
import '../../models/profile.dart';
import '../../providers/app_providers.dart';
import '../../services/food_quick_add_service.dart';
import '../../services/food_voice_note_recorder.dart';
import '../../widgets/fitforge_loading_indicator.dart';
import '../../widgets/food/barcode_scanner_view.dart';
import '../../core/theme/app_accent.dart';
import 'barcode_product_register_screen.dart';
import 'food_detail_screen.dart';

enum FoodAddMode { search, barcode, photo, quick, manual }

class FoodAddRouteArgs {
  final MealType mealType;
  final DateTime day;
  final bool onboardingMode;
  final FoodAddMode? initialMode;

  const FoodAddRouteArgs({
    required this.mealType,
    required this.day,
    this.onboardingMode = false,
    this.initialMode,
  });
}

final foodAddRouteArgsProvider =
    StateProvider<FoodAddRouteArgs?>((ref) => null);

class FoodAddScreen extends ConsumerStatefulWidget {
  final MealType mealType;
  final DateTime day;
  final bool onboardingMode;
  final FoodAddMode? initialMode;

  const FoodAddScreen({
    super.key,
    required this.mealType,
    required this.day,
    this.onboardingMode = false,
    this.initialMode,
  });

  @override
  ConsumerState<FoodAddScreen> createState() => _FoodAddScreenState();
}

class _FoodAddScreenState extends ConsumerState<FoodAddScreen> {
  FoodAddMode _mode = FoodAddMode.search;
  final _filterController = TextEditingController();
  final _quickController = TextEditingController();
  bool _loading = false;
  List<FoodEntry> _recent = const [];
  List<ManualFoodTemplate> _manualSaved = const [];
  List<CatalogFood> _catalogResults = const [];
  bool _catalogSearching = false;
  Timer? _catalogDebounce;
  List<FoodNutritionEstimate> _offResults = const [];
  bool _offSearching = false;
  Timer? _offDebounce;

  @override
  void initState() {
    super.initState();
    if (widget.initialMode != null) {
      _mode = widget.initialMode!;
    }
    _loadRecent();
    _loadManualSaved();
    _filterController.addListener(_onFilterChanged);
  }

  void _onFilterChanged() {
    _loadRecent();
    _catalogDebounce?.cancel();
    _offDebounce?.cancel();
    final query = _filterController.text.trim();
    if (query.length < 2) {
      if (_catalogResults.isNotEmpty ||
          _catalogSearching ||
          _offResults.isNotEmpty ||
          _offSearching) {
        setState(() {
          _catalogResults = const [];
          _catalogSearching = false;
          _offResults = const [];
          _offSearching = false;
        });
      }
      return;
    }
    final searchPackaged = query.length >= 3;
    setState(() {
      _catalogSearching = true;
      _offSearching = searchPackaged;
      if (!searchPackaged) _offResults = const [];
    });
    _catalogDebounce = Timer(const Duration(milliseconds: 300), () async {
      final results = await ref.read(catalogFoodServiceProvider).search(query);
      if (!mounted || _filterController.text.trim() != query) return;
      setState(() {
        _catalogResults = results;
        _catalogSearching = false;
      });
    });
    // Open Food Facts: debounce más largo (servicio externo con rate limit).
    if (searchPackaged) {
      _offDebounce = Timer(const Duration(milliseconds: 800), () async {
        final results =
            await ref.read(openFoodFactsServiceProvider).searchByText(query);
        if (!mounted || _filterController.text.trim() != query) return;
        setState(() {
          _offResults = results;
          _offSearching = false;
        });
      });
    }
  }

  Future<void> _loadManualSaved() async {
    final userId = ref.read(authUserIdProvider);
    if (userId == null) {
      if (mounted) setState(() => _manualSaved = const []);
      return;
    }
    final saved = await ref.read(localManualFoodStoreProvider).getAll(userId);
    if (mounted) setState(() => _manualSaved = saved);
  }

  Future<void> _loadRecent() async {
    final remote = await ref.read(foodServiceProvider).getDistinctRecentFoods(
          query: _filterController.text,
        );
    final userId = ref.read(authUserIdProvider);
    final local = userId == null
        ? const <ManualFoodTemplate>[]
        : await ref.read(localManualFoodStoreProvider).search(
              userId,
              query: _filterController.text,
            );
    final localEntries = local
        .map((template) => template.toPreviewEntry(mealType: widget.mealType))
        .toList();
    final seen = <String>{};
    final merged = <FoodEntry>[];
    for (final entry in [...localEntries, ...remote]) {
      final key = '${entry.name.toLowerCase()}|${entry.source.name}';
      if (seen.add(key)) merged.add(entry);
    }
    if (mounted) setState(() => _recent = merged);
  }

  @override
  void dispose() {
    _catalogDebounce?.cancel();
    _offDebounce?.cancel();
    _filterController.dispose();
    _quickController.dispose();
    super.dispose();
  }

  String get _mealTitle => context.l10n.mealLabel(widget.mealType);

  Future<void> _openDetail(
    FoodNutritionEstimate estimate,
    FoodEntrySource source, {
    String? originalQuery,
    List<int>? imageBytes,
  }) {
    final args = FoodDetailRouteArgs(
      estimate: estimate,
      mealType: widget.mealType,
      day: widget.day,
      source: source,
      originalQuery: originalQuery,
      imageBytes: imageBytes,
      onboardingMode: widget.onboardingMode,
    );
    ref.read(foodDetailRouteArgsProvider.notifier).state = args;
    return context.push<void>(
      '/food/detail',
      extra: {
        'estimate': estimate,
        'meal': widget.mealType,
        'day': widget.day,
        'source': source,
        if (widget.onboardingMode) 'onboarding': true,
        if (originalQuery != null) 'originalQuery': originalQuery,
        if (imageBytes != null) 'imageBytes': imageBytes,
      },
    );
  }

  void _openFromEntry(FoodEntry entry) {
    _openDetail(FoodNutritionEstimate.fromEntry(entry), entry.source);
  }

  void _openFromManualTemplate(ManualFoodTemplate template) {
    _openDetail(template.toEstimate(), FoodEntrySource.manual);
  }

  void _openFromCatalog(CatalogFood food) {
    final languageCode = ref.read(preferredLanguageProvider);
    _openDetail(food.toEstimate(languageCode), FoodEntrySource.search);
  }

  Future<void> _lookupBarcode(String code) async {
    if (_loading) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _loading = true);
    try {
      final local =
          await ref.read(catalogFoodServiceProvider).lookupBarcode(code);
      if (!mounted) return;
      if (local != null) {
        setState(() => _loading = false);
        await _openDetail(
          local.toEstimate(ref.read(preferredLanguageProvider)),
          FoodEntrySource.barcode,
        );
        return;
      }
      final estimate =
          await ref.read(openFoodFactsServiceProvider).lookupBarcode(code);
      if (!mounted) return;
      if (estimate == null) {
        setState(() => _loading = false);
        final register =
            await BarcodeProductRegisterScreen.offer(context, l10n);
        if (!register || !mounted) return;
        final food = await Navigator.of(context).push<CatalogFood>(
          MaterialPageRoute(
            builder: (_) => BarcodeProductRegisterScreen(barcode: code),
          ),
        );
        if (food != null && mounted) {
          await _openDetail(
            food.toEstimate(ref.read(preferredLanguageProvider)),
            FoodEntrySource.barcode,
          );
        }
        return;
      }
      setState(() => _loading = false);
      await _openDetail(estimate, FoodEntrySource.barcode);
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.foodBarcodeLookupFailed)),
      );
    } finally {
      if (mounted && _loading) setState(() => _loading = false);
    }
  }

  Future<void> _saveManualTemplate(ManualFoodTemplate template) async {
    final userId = ref.read(authUserIdProvider);
    if (userId == null) return;
    await ref.read(localManualFoodStoreProvider).save(
          userId: userId,
          id: template.id,
          name: template.name,
          caloriesKcal: template.caloriesKcal,
          proteinG: template.proteinG,
          carbsG: template.carbsG,
          fatG: template.fatG,
          fiberG: template.fiberG,
          servingDescription: template.servingDescription,
        );
    await _loadManualSaved();
    await _loadRecent();
  }

  Future<void> _quickAddWithAi() async {
    final description = FoodQuickAddService.clampQuery(_quickController.text);
    if (description.isEmpty) return;
    if (description != _quickController.text.trim()) {
      _quickController.text = description;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n
                .inputCharLimitTrimmed(FoodQuickAddService.maxQueryLength),
          ),
        ),
      );
    }

    setState(() => _loading = true);
    try {
      final profile = await ref.read(profileProvider.future);
      final estimate = await ref.read(foodQuickAddServiceProvider).estimate(
            query: description,
            profile: profile,
          );
      if (!mounted) return;
      if (estimate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.foodAiFailed)),
        );
        return;
      }
      _openDetail(estimate, FoodEntrySource.quick, originalQuery: description);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _quickAddWithVoiceNote(FoodVoiceNoteResult recording) async {
    final l10n = context.l10n;
    setState(() => _loading = true);
    try {
      final profile = await ref.read(profileProvider.future);
      final ai = ref.read(aiCoachServiceProvider);

      final transcript = await ai.transcribeFoodVoiceNote(
        audioBytes: recording.bytes,
        mimeType: recording.mimeType,
        fileExtension: recording.fileExtension,
        profile: profile,
      );

      if (!mounted) return;

      final query = transcript?.trim();
      if (query == null || query.isEmpty) {
        final provider = profile?.aiProvider ?? AiProvider.none;
        final unsupportedAnthropic = provider == AiProvider.anthropic &&
            !AiSecrets.hasEmbeddedOpenAi &&
            (await ref
                        .read(profileServiceProvider)
                        .getUserStoredApiKey(AiProvider.openai))
                    ?.isNotEmpty !=
                true;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              unsupportedAnthropic
                  ? l10n.foodQuickAddVoiceNoteUnsupportedProvider
                  : l10n.foodQuickAddVoiceNoteFailed,
            ),
          ),
        );
        return;
      }

      final capped = FoodQuickAddService.clampQuery(query);
      if (capped.length < query.length && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.inputCharLimitTrimmed(FoodQuickAddService.maxQueryLength),
            ),
          ),
        );
      }
      _quickController.text = capped;

      final estimate = await ref.read(foodQuickAddServiceProvider).estimate(
            query: capped,
            profile: profile,
          );

      if (!mounted) return;
      if (estimate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.foodAiFailed)),
        );
        return;
      }
      _openDetail(estimate, FoodEntrySource.quick, originalQuery: query);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _processFoodImage(XFile image) async {
    final profile = await ref.read(profileProvider.future);
    if (profile == null || !profile.canUseFoodPhotoAi) {
      if (mounted) PlanUpgrade.openPlan(context);
      return;
    }

    final bytes = await image.readAsBytes();
    if (!mounted) return;

    final extraContext = await _askPhotoContext(bytes);
    if (extraContext == null || !mounted) return;

    setState(() => _loading = true);
    try {
      final estimate =
          await ref.read(aiCoachServiceProvider).estimateFoodFromImage(
                imageBytes: bytes,
                profile: profile,
                userContext: extraContext,
              );
      if (!mounted) return;
      if (estimate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.foodAiFailed)),
        );
        return;
      }
      _openDetail(estimate, FoodEntrySource.aiPhoto, imageBytes: bytes);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<String?> _askPhotoContext(List<int> imageBytes) {
    return showDialog<String>(
      context: context,
      builder: (ctx) => _FoodPhotoContextDialog(imageBytes: imageBytes),
    );
  }

  Future<void> _pickFoodImage(ImageSource source) async {
    // The vision model downsizes to a 768 px short side, so more pixels only slow the upload.
    final image = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 82,
    );
    if (image == null || !mounted) return;
    await _processFoodImage(image);
  }

  String _foodPhotoLockMessage(AppLocalizations l10n, UserProfile? profile) {
    if (profile?.subscriptionTier.isFree ?? true) {
      return l10n.bringYourOwnAiSubtitle;
    }
    return l10n.featureGymratProOnly;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profile = ref.watch(profileProvider).value;
    final photoAllowed = profile?.canUseFoodPhotoAi ?? false;
    final barcodeAllowed = profile?.canUseFoodBarcode ?? false;
    final summaryAsync = ref.watch(dailyNutritionProvider);
    final mealEaten =
        summaryAsync.valueOrNull?.eatenForMeal(widget.mealType).caloriesKcal ??
            0;
    final mealGoal =
        summaryAsync.valueOrNull?.mealCalorieGoal(widget.mealType) ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_mealTitle, style: const TextStyle(fontSize: 16)),
            Text(
              l10n.foodMealGoalPlaceholder(mealEaten, mealGoal),
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _ModeTabs(
                  key: TutorialTargets.foodAddModesKey,
                  mode: _mode,
                  photoLocked: !photoAllowed,
                  barcodeLocked: !barcodeAllowed,
                  onPhotoLockedTap: () => PlanUpgrade.openPlan(context),
                  onBarcodeLockedTap: () => PlanUpgrade.openPlan(context),
                  onChanged: (m) {
                    if (m == FoodAddMode.photo && !photoAllowed) {
                      PlanUpgrade.openPlan(context);
                      return;
                    }
                    if (m == FoodAddMode.barcode && !barcodeAllowed) {
                      PlanUpgrade.openPlan(context);
                      return;
                    }
                    setState(() => _mode = m);
                    if (m == FoodAddMode.manual) _loadManualSaved();
                  },
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: switch (_mode) {
                    FoodAddMode.search => _SearchPane(
                        filterController: _filterController,
                        recent: _recent,
                        catalogResults: _catalogResults,
                        catalogSearching: _catalogSearching,
                        offResults: _offResults,
                        offSearching: _offSearching,
                        languageCode: ref.watch(preferredLanguageProvider),
                        onSelect: _openFromEntry,
                        onSelectCatalog: _openFromCatalog,
                        onSelectPackaged: (estimate) =>
                            _openDetail(estimate, FoodEntrySource.search),
                      ),
                    FoodAddMode.barcode => barcodeAllowed
                        ? FoodBarcodeScannerView(
                            onDetected: _lookupBarcode,
                          )
                        : _PhotoPane(
                            locked: true,
                            lockedMessage: l10n.featureGymratPlansOnly,
                            onLockedTap: () => PlanUpgrade.openPlan(context),
                            onPickImage: (_) async {},
                          ),
                    FoodAddMode.quick => _QuickAddPane(
                        controller: _quickController,
                        onSubmit: _quickAddWithAi,
                        onVoiceNote: _quickAddWithVoiceNote,
                        busy: _loading,
                        languageCode: ref.watch(preferredLanguageProvider),
                      ),
                    FoodAddMode.manual => _ManualAddPane(
                        saved: _manualSaved,
                        onContinue: (template) async {
                          await _saveManualTemplate(template);
                          if (!mounted) return;
                          _openFromManualTemplate(template);
                        },
                        onSelectSaved: _openFromManualTemplate,
                        onDeleteSaved: (id) async {
                          final userId = ref.read(authUserIdProvider);
                          if (userId == null) return;
                          await ref
                              .read(localManualFoodStoreProvider)
                              .delete(userId, id);
                          await _loadManualSaved();
                          await _loadRecent();
                        },
                      ),
                    FoodAddMode.photo => _PhotoPane(
                        locked: !photoAllowed,
                        lockedMessage: _foodPhotoLockMessage(l10n, profile),
                        onLockedTap: photoAllowed
                            ? null
                            : () => PlanUpgrade.openPlan(context),
                        onPickImage: _pickFoodImage,
                      ),
                  },
                ),
              ),
            ],
          ),
          if (_loading)
            const ColoredBox(
              color: Colors.black54,
              child: Center(child: FitForgeLoadingIndicator(size: 80)),
            ),
        ],
      ),
    );
  }
}

class _SearchPane extends StatelessWidget {
  final TextEditingController filterController;
  final List<FoodEntry> recent;
  final List<CatalogFood> catalogResults;
  final bool catalogSearching;
  final List<FoodNutritionEstimate> offResults;
  final bool offSearching;
  final String languageCode;
  final ValueChanged<FoodEntry> onSelect;
  final ValueChanged<CatalogFood> onSelectCatalog;
  final ValueChanged<FoodNutritionEstimate> onSelectPackaged;

  const _SearchPane({
    required this.filterController,
    required this.recent,
    required this.catalogResults,
    required this.catalogSearching,
    required this.offResults,
    required this.offSearching,
    required this.languageCode,
    required this.onSelect,
    required this.onSelectCatalog,
    required this.onSelectPackaged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final searching = filterController.text.trim().length >= 2;
    final showCatalogSection =
        searching && (catalogResults.isNotEmpty || catalogSearching);
    final showPackagedSection =
        searching && (offResults.isNotEmpty || offSearching);
    final showEmptyState = !catalogSearching &&
        !offSearching &&
        catalogResults.isEmpty &&
        offResults.isEmpty &&
        recent.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          key: TutorialTargets.foodAddSearchKey,
          controller: filterController,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.foodSearchHint,
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: showEmptyState
              ? Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    searching ? l10n.foodCatalogNoResults : l10n.foodNoRecent,
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                )
              : ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  children: [
                    if (showCatalogSection) ...[
                      Text(
                        l10n.foodCatalogSection,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 8),
                      if (catalogSearching && catalogResults.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2.5),
                            ),
                          ),
                        )
                      else
                        ...catalogResults.map(
                          (food) => _CatalogFoodTile(
                            food: food,
                            languageCode: languageCode,
                            onTap: () => onSelectCatalog(food),
                          ),
                        ),
                      const SizedBox(height: 12),
                    ],
                    if (recent.isNotEmpty) ...[
                      Text(
                        l10n.foodRecentSearches,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 8),
                      ...recent.map(
                        (entry) => _RecentFoodTile(
                            entry: entry, onTap: () => onSelect(entry)),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (showPackagedSection) ...[
                      Text(
                        l10n.foodPackagedSection,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 8),
                      if (offSearching && offResults.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2.5),
                            ),
                          ),
                        )
                      else
                        ...offResults.map(
                          (estimate) => _PackagedFoodTile(
                            estimate: estimate,
                            onTap: () => onSelectPackaged(estimate),
                          ),
                        ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _PackagedFoodTile extends StatelessWidget {
  final FoodNutritionEstimate estimate;
  final VoidCallback onTap;

  const _PackagedFoodTile({required this.estimate, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final brand = estimate.brand;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        title: Text(
          brand != null && brand.isNotEmpty
              ? '${estimate.name} · $brand'
              : estimate.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${QuantityFormat.kcal(estimate.caloriesKcal)}, ${estimate.servingDescription ?? FoodServingParser.formatAmount(estimate.referenceAmount, estimate.amountUnit)}',
        ),
        trailing: IconButton(
          icon: Icon(Icons.add_circle, color: context.accentColor),
          onPressed: onTap,
        ),
      ),
    );
  }
}

class _CatalogFoodTile extends StatelessWidget {
  final CatalogFood food;
  final String languageCode;
  final VoidCallback onTap;

  const _CatalogFoodTile({
    required this.food,
    required this.languageCode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final serving = food.localizedServingLabel(languageCode);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        title: Text(
          food.localizedName(languageCode),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${QuantityFormat.kcal(food.servingCalories)}${serving.isNotEmpty ? ', $serving' : ''}',
        ),
        trailing: IconButton(
          icon: Icon(Icons.add_circle, color: context.accentColor),
          onPressed: onTap,
        ),
      ),
    );
  }
}

class _RecentFoodTile extends StatelessWidget {
  final FoodEntry entry;
  final VoidCallback onTap;

  const _RecentFoodTile({required this.entry, required this.onTap});

  bool get _isAi =>
      entry.source == FoodEntrySource.aiPhoto ||
      entry.source == FoodEntrySource.aiText ||
      entry.source == FoodEntrySource.quick;

  bool get _isManual =>
      entry.source == FoodEntrySource.manual && entry.userId == 'local';

  @override
  Widget build(BuildContext context) {
    final serving = entry.servingDescription;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        title: Row(
          children: [
            Expanded(
                child: Text(entry.name,
                    maxLines: 1, overflow: TextOverflow.ellipsis)),
            if (_isAi)
              Icon(Icons.auto_awesome, size: 16, color: context.accentColor),
            if (_isManual)
              const Icon(Icons.edit_note, size: 16, color: AppColors.textMuted),
          ],
        ),
        subtitle: Text(
          '${QuantityFormat.kcal(entry.caloriesKcal)}${serving != null ? ', $serving' : ''}',
        ),
        trailing: IconButton(
          icon: Icon(Icons.add_circle, color: context.accentColor),
          onPressed: onTap,
        ),
      ),
    );
  }
}

class _ManualAddPane extends StatefulWidget {
  final List<ManualFoodTemplate> saved;
  final Future<void> Function(ManualFoodTemplate template) onContinue;
  final void Function(ManualFoodTemplate template) onSelectSaved;
  final Future<void> Function(String id) onDeleteSaved;

  const _ManualAddPane({
    required this.saved,
    required this.onContinue,
    required this.onSelectSaved,
    required this.onDeleteSaved,
  });

  @override
  State<_ManualAddPane> createState() => _ManualAddPaneState();
}

class _ManualAddPaneState extends State<_ManualAddPane> {
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();
  final _fiberController = TextEditingController();
  final _servingController = TextEditingController();
  bool _submitting = false;
  String? _editingId;

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _fiberController.dispose();
    _servingController.dispose();
    super.dispose();
  }

  double _parseDouble(String text) =>
      double.tryParse(text.replaceAll(',', '.')) ?? 0;

  Future<void> _submit() async {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    final calories = int.tryParse(_caloriesController.text.trim());

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.foodManualNameRequired)),
      );
      return;
    }
    if (calories == null || calories <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.foodManualCaloriesRequired)),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final gramsText = _servingController.text.trim();
      final grams = double.tryParse(gramsText.replaceAll(',', '.'));
      final referenceGrams = grams != null && grams > 0 ? grams : 100.0;
      final servingDescription = gramsText.isEmpty
          ? null
          : FoodServingParser.formatAmount(referenceGrams, 'g');

      final template = ManualFoodTemplate(
        id: _editingId ?? '',
        name: name,
        caloriesKcal: calories,
        proteinG: _parseDouble(_proteinController.text),
        carbsG: _parseDouble(_carbsController.text),
        fatG: _parseDouble(_fatController.text),
        fiberG: _parseDouble(_fiberController.text),
        servingDescription: servingDescription,
        updatedAt: DateTime.now(),
      );
      await widget.onContinue(template);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _fillFromSaved(ManualFoodTemplate template) {
    _editingId = template.id;
    _nameController.text = template.name;
    _caloriesController.text = '${template.caloriesKcal}';
    _proteinController.text =
        template.proteinG > 0 ? template.proteinG.toStringAsFixed(1) : '';
    _carbsController.text =
        template.carbsG > 0 ? template.carbsG.toStringAsFixed(1) : '';
    _fatController.text =
        template.fatG > 0 ? template.fatG.toStringAsFixed(1) : '';
    _fiberController.text =
        template.fiberG > 0 ? template.fiberG.toStringAsFixed(1) : '';
    final grams =
        FoodServingParser.amountFromDescription(template.servingDescription);
    _servingController.text = grams != null && grams > 0
        ? (grams == grams.roundToDouble()
            ? '${grams.toInt()}'
            : grams.toStringAsFixed(1))
        : '';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    InputDecoration decoration(String label) => InputDecoration(
          labelText: label,
          isDense: true,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.foodManualAddHint,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView(
            children: [
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                decoration: decoration(l10n.foodNameLabel),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _caloriesController,
                keyboardType: TextInputType.number,
                decoration: decoration(l10n.foodCaloriesLabel),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _proteinController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: decoration('${l10n.macroProtein} (g)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _carbsController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: decoration('${l10n.macroCarbs} (g)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _fatController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: decoration('${l10n.macroFat} (g)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _fiberController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: decoration('${l10n.macroFiber} (g)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _servingController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: decoration(l10n.foodManualGramsLabel),
              ),
              SizedBox(height: 16),
              FilledButton(
                onPressed: _submitting ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: context.accentColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                ),
                child: _submitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Text(l10n.foodManualAddAction),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.foodManualSavedFoods,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, color: AppColors.textMuted),
              ),
              const SizedBox(height: 8),
              if (widget.saved.isEmpty)
                Text(l10n.foodManualNoSaved,
                    style: const TextStyle(color: AppColors.textMuted))
              else
                ...widget.saved.map(
                  (template) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(template.name,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle:
                          Text(QuantityFormat.kcal(template.caloriesKcal)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: l10n.edit,
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            onPressed: () => _fillFromSaved(template),
                          ),
                          IconButton(
                            tooltip: l10n.delete,
                            icon: const Icon(Icons.delete_outline,
                                size: 20, color: AppColors.error),
                            onPressed: () => widget.onDeleteSaved(template.id),
                          ),
                          IconButton(
                            icon: Icon(Icons.add_circle,
                                color: context.accentColor),
                            onPressed: () => widget.onSelectSaved(template),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickAddPane extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSubmit;
  final Future<void> Function(FoodVoiceNoteResult recording) onVoiceNote;
  final bool busy;
  final String languageCode;

  const _QuickAddPane({
    required this.controller,
    required this.onSubmit,
    required this.onVoiceNote,
    required this.busy,
    required this.languageCode,
  });

  @override
  State<_QuickAddPane> createState() => _QuickAddPaneState();
}

class _QuickAddPaneState extends State<_QuickAddPane>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final SpeechToText _speech = SpeechToText();
  final FoodVoiceNoteRecorder _voiceNoteRecorder = FoodVoiceNoteRecorder();
  bool _speechReady = false;
  bool _listening = false;
  bool _starting = false;
  bool _voiceNoteRecording = false;
  bool _voiceNoteFinishing = false;
  Duration _voiceNoteElapsed = Duration.zero;
  String _dictationPrefix = '';
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      lowerBound: 0.35,
      upperBound: 1,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _pulseController.reverse();
        } else if (status == AnimationStatus.dismissed) {
          _pulseController.forward();
        }
      });
    _initSpeech();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulseController.dispose();
    if (_listening) {
      VoiceMicGate.release();
      _speech.stop();
    }
    if (_voiceNoteRecording) VoiceMicGate.release();
    unawaited(_voiceNoteRecorder.shutdown());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      if (_voiceNoteRecording && !_voiceNoteFinishing) {
        unawaited(_finishVoiceNote());
      }
    }
  }

  void _setListening(bool value) {
    if (_listening == value) return;
    _listening = value;
    if (value) {
      VoiceMicGate.acquire();
    } else {
      VoiceMicGate.release();
    }
    if (value) {
      _pulseController.forward(from: 0.35);
    } else {
      _pulseController.stop();
      _pulseController.value = 1;
    }
  }

  Future<void> _initSpeech() async {
    final ready = await _speech.initialize(
      onStatus: (status) {
        if (!mounted) return;
        if (status == 'listening') {
          setState(() {
            _starting = false;
            _setListening(true);
          });
        } else if (status == 'done' ||
            status == 'notListening' ||
            status == 'stopped') {
          setState(() {
            _starting = false;
            _setListening(false);
          });
        }
      },
      onError: (_) {
        if (!mounted) return;
        setState(() {
          _starting = false;
          _setListening(false);
        });
      },
    );
    if (mounted) setState(() => _speechReady = ready);
  }

  String _speechLocaleId() => widget.languageCode;

  Future<void> _toggleDictation() async {
    final l10n = context.l10n;

    if (_voiceNoteRecording || _voiceNoteFinishing || widget.busy) return;

    if (_listening || _starting) {
      await _speech.stop();
      if (mounted) {
        setState(() {
          _starting = false;
          _setListening(false);
        });
      }
      return;
    }

    setState(() => _starting = true);
    FocusManager.instance.primaryFocus?.unfocus();

    final permission = await Permission.microphone.request();
    if (!permission.isGranted) {
      if (!mounted) return;
      setState(() => _starting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.foodQuickAddDictatePermissionDenied)),
      );
      return;
    }

    if (!_speechReady) {
      await _initSpeech();
    }
    if (!_speechReady) {
      if (!mounted) return;
      setState(() => _starting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.foodQuickAddDictateUnavailable)),
      );
      return;
    }

    _dictationPrefix = widget.controller.text.trim();
    final locales = await _speech.locales();
    final locale = SpeechLocaleUtils.resolveLocaleId(
      languageCode: _speechLocaleId(),
      available: locales,
    );
    if (locale == null) {
      if (!mounted) return;
      setState(() => _starting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.foodQuickAddDictateLocaleUnavailable)),
      );
      return;
    }

    try {
      await _speech.listen(
        onResult: (result) {
          if (!mounted) return;
          final words = result.recognizedWords.trim();
          if (words.isEmpty) return;
          final spacer = _dictationPrefix.isEmpty ? '' : ' ';
          final next = '$_dictationPrefix$spacer$words';
          final max = FoodQuickAddService.maxQueryLength;
          final over = next.length > max;
          widget.controller.text = over ? next.substring(0, max) : next;
          widget.controller.selection = TextSelection.collapsed(
            offset: widget.controller.text.length,
          );
          if (over) {
            unawaited(_speech.stop());
            setState(() {
              _starting = false;
              _setListening(false);
            });
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(l10n.inputCharLimitTrimmed(max))),
              );
          }
        },
        listenOptions: SpeechListenOptions(
          localeId: locale,
          listenMode: ListenMode.dictation,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _starting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.foodQuickAddDictateUnavailable)),
      );
      return;
    }

    if (!mounted) return;
    setState(() {
      _starting = false;
      _setListening(true);
    });
  }

  bool get _dictationActive => _starting || _listening;
  bool get _voiceNoteActive => _voiceNoteRecording || _voiceNoteFinishing;
  bool get _inputLocked => widget.busy || _voiceNoteActive;

  Future<void> _startVoiceNote() async {
    final l10n = context.l10n;
    if (_dictationActive || _voiceNoteActive || widget.busy) return;

    FocusManager.instance.primaryFocus?.unfocus();

    final permission = await Permission.microphone.request();
    if (!mounted) return;
    if (!permission.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.foodQuickAddDictatePermissionDenied)),
      );
      return;
    }

    if (!await _voiceNoteRecorder.hasPermission()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.foodQuickAddVoiceNoteUnavailable)),
      );
      return;
    }

    try {
      await _voiceNoteRecorder.start(
        onTick: (elapsed) {
          if (!mounted) return;
          setState(() {
            _voiceNoteRecording = true;
            _voiceNoteElapsed = elapsed;
          });
        },
        onMaxDuration: _finishVoiceNote,
      );
      if (!mounted) return;
      VoiceMicGate.acquire();
      setState(() {
        _voiceNoteRecording = true;
        _voiceNoteElapsed = Duration.zero;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _voiceNoteRecording = false;
        _voiceNoteElapsed = Duration.zero;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.foodQuickAddVoiceNoteUnavailable)),
      );
    }
  }

  Future<void> _finishVoiceNote() async {
    if (!_voiceNoteRecording || _voiceNoteFinishing) return;
    if (!mounted) return;

    final l10n = context.l10n;

    VoiceMicGate.release();
    setState(() {
      _voiceNoteFinishing = true;
      _voiceNoteRecording = false;
    });

    try {
      final recording = await _voiceNoteRecorder.stop();
      if (!mounted) return;
      if (recording == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.foodQuickAddVoiceNoteFailed)),
        );
        return;
      }
      await widget.onVoiceNote(recording);
    } finally {
      if (mounted) {
        setState(() {
          _voiceNoteFinishing = false;
          _voiceNoteElapsed = Duration.zero;
        });
      }
    }
  }

  Future<void> _toggleVoiceNote() async {
    if (_voiceNoteRecording) {
      await _finishVoiceNote();
      return;
    }
    await _startVoiceNote();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = context.accentColor;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: bottomInset > 0 ? bottomInset + 12 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_dictationActive)
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: _listening ? 0.16 : 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: accent.withValues(alpha: _listening ? 0.75 : 0.35),
                  width: _listening ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  if (_starting)
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: accent),
                    )
                  else
                    ScaleTransition(
                      scale: _pulseController,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.mic,
                            color: Colors.white, size: 20),
                      ),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _starting
                              ? l10n.foodQuickAddDictatePreparing
                              : l10n.foodQuickAddDictateListening,
                          style: TextStyle(
                            color: accent,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        if (_listening) ...[
                          const SizedBox(height: 2),
                          Text(
                            l10n.foodQuickAddDictateStop,
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (_dictationActive)
                    IconButton(
                      tooltip: l10n.foodQuickAddDictateStop,
                      onPressed: _toggleDictation,
                      icon: Icon(Icons.stop_circle, color: accent, size: 28),
                    ),
                ],
              ),
            ),
          if (_voiceNoteActive)
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.error
                      .withValues(alpha: _voiceNoteRecording ? 0.75 : 0.35),
                  width: _voiceNoteRecording ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  if (_voiceNoteFinishing)
                    const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: AppColors.error),
                    )
                  else
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.fiber_manual_record,
                          color: Colors.white, size: 20),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _voiceNoteFinishing
                              ? l10n.foodQuickAddVoiceNoteProcessing
                              : l10n.foodQuickAddVoiceNoteRecording(
                                  _voiceNoteElapsed.inSeconds),
                          style: const TextStyle(
                            color: AppColors.error,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        if (_voiceNoteRecording) ...[
                          const SizedBox(height: 2),
                          Text(
                            l10n.foodQuickAddVoiceNoteStop,
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (_voiceNoteRecording)
                    IconButton(
                      tooltip: l10n.foodQuickAddVoiceNoteStop,
                      onPressed: _toggleVoiceNote,
                      icon: const Icon(Icons.stop_circle,
                          color: AppColors.error, size: 28),
                    ),
                ],
              ),
            ),
          Text(
            l10n.foodQuickAddHint,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.foodQuickAddSpecificityHint,
            style: TextStyle(
              color: accent.withValues(alpha: 0.85),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: widget.controller,
            autofocus: true,
            enabled: !_inputLocked,
            minLines: 3,
            maxLines: 5,
            maxLength: FoodQuickAddService.maxQueryLength,
            decoration: InputDecoration(
              hintText: l10n.foodQuickAddPlaceholder,
              alignLabelWithHint: true,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: _voiceNoteRecording
                      ? AppColors.error
                      : _listening
                          ? accent
                          : AppColors.border,
                  width: (_voiceNoteRecording || _listening) ? 2 : 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: _voiceNoteRecording
                      ? AppColors.error
                      : _listening
                          ? accent
                          : accent.withValues(alpha: 0.8),
                  width: (_voiceNoteRecording || _listening) ? 2 : 1.5,
                ),
              ),
              suffixIcon: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: IconButton(
                  tooltip: _dictationActive
                      ? l10n.foodQuickAddDictateStop
                      : l10n.foodQuickAddDictate,
                  onPressed: _inputLocked ? null : _toggleDictation,
                  icon: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _listening
                          ? accent
                          : _starting
                              ? accent.withValues(alpha: 0.2)
                              : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _dictationActive ? Icons.mic : Icons.mic_none_outlined,
                      color: _listening ? Colors.white : accent,
                    ),
                  ),
                ),
              ),
            ),
            buildCounter: (
              context, {
              required currentLength,
              required isFocused,
              maxLength,
            }) {
              if (maxLength == null) return null;
              return Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    l10n.coachMessageCharCounter(currentLength, maxLength),
                    style: TextStyle(
                      fontSize: 11,
                      color: currentLength >= maxLength
                          ? Theme.of(context).colorScheme.error
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _inputLocked ? null : _toggleDictation,
            icon: Icon(
              _dictationActive
                  ? Icons.stop_circle_outlined
                  : Icons.mic_none_outlined,
              color: _dictationActive ? AppColors.error : accent,
            ),
            label: Text(_dictationActive
                ? l10n.foodQuickAddDictateStop
                : l10n.foodQuickAddDictate),
            style: OutlinedButton.styleFrom(
              foregroundColor: _dictationActive ? AppColors.error : accent,
              side: BorderSide(
                color: _dictationActive
                    ? AppColors.error.withValues(alpha: 0.55)
                    : accent.withValues(alpha: 0.45),
              ),
              minimumSize: const Size.fromHeight(44),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.foodQuickAddVoiceNoteHint,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: (_inputLocked && !_voiceNoteRecording)
                ? null
                : _toggleVoiceNote,
            icon: Icon(
              _voiceNoteRecording
                  ? Icons.stop_circle_outlined
                  : Icons.graphic_eq_rounded,
              color: _voiceNoteRecording ? AppColors.error : accent,
            ),
            label: Text(
              _voiceNoteRecording
                  ? l10n.foodQuickAddVoiceNoteStop
                  : l10n.foodQuickAddVoiceNote,
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: _voiceNoteRecording ? AppColors.error : accent,
              side: BorderSide(
                color: _voiceNoteRecording
                    ? AppColors.error.withValues(alpha: 0.55)
                    : accent.withValues(alpha: 0.45),
              ),
              minimumSize: const Size.fromHeight(44),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _inputLocked ? null : widget.onSubmit,
            icon: const Icon(Icons.auto_awesome),
            label: Text(l10n.foodQuickAddAction),
            style: FilledButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoPane extends StatelessWidget {
  final bool locked;
  final String lockedMessage;
  final VoidCallback? onLockedTap;
  final Future<void> Function(ImageSource source) onPickImage;

  const _PhotoPane({
    required this.locked,
    required this.lockedMessage,
    this.onLockedTap,
    required this.onPickImage,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (locked) {
      return InkWell(
        onTap: onLockedTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline,
                size: 48, color: AppColors.textMuted.withValues(alpha: 0.7)),
            const SizedBox(height: 16),
            Text(
              lockedMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onLockedTap,
              style: FilledButton.styleFrom(
                backgroundColor: context.accentColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(180, 48),
              ),
              child: Text(l10n.subscriptionSeePlans),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Container(
          height: 160,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.cardElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Icon(Icons.photo_camera_outlined,
              size: 64, color: context.accentColor),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.foodPhotoHint,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => onPickImage(ImageSource.camera),
          icon: Icon(Icons.camera_alt),
          label: Text(l10n.foodPhotoAction),
          style: FilledButton.styleFrom(
            backgroundColor: context.accentColor,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => onPickImage(ImageSource.gallery),
          icon: Icon(Icons.photo_library_outlined),
          label: Text(l10n.foodPhotoGalleryAction),
          style: OutlinedButton.styleFrom(
            foregroundColor: context.accentColor,
            side: BorderSide(color: context.accentColor),
            minimumSize: const Size.fromHeight(48),
          ),
        ),
      ],
    );
  }
}

class _ModeTabs extends StatelessWidget {
  final FoodAddMode mode;
  final bool photoLocked;
  final bool barcodeLocked;
  final VoidCallback onPhotoLockedTap;
  final VoidCallback onBarcodeLockedTap;
  final ValueChanged<FoodAddMode> onChanged;

  const _ModeTabs({
    super.key,
    required this.mode,
    required this.photoLocked,
    required this.barcodeLocked,
    required this.onPhotoLockedTap,
    required this.onBarcodeLockedTap,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (FoodAddMode.search, Icons.search, l10n.foodModeSearch, false),
      (FoodAddMode.quick, Icons.bolt, l10n.foodModeQuick, false),
      (
        FoodAddMode.photo,
        Icons.photo_camera_outlined,
        l10n.foodModePhoto,
        photoLocked
      ),
      (
        FoodAddMode.barcode,
        Icons.qr_code_scanner,
        l10n.foodModeBarcode,
        barcodeLocked
      ),
      (FoodAddMode.manual, Icons.edit_note, l10n.foodModeManual, false),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: items.map((item) {
          final foodMode = item.$1;
          final locked = item.$4;
          final selected = mode == foodMode;
          final accent = locked ? AppColors.textMuted : context.accentColor;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: InkWell(
              onTap: () {
                if (locked) {
                  if (foodMode == FoodAddMode.photo) {
                    onPhotoLockedTap();
                  } else if (foodMode == FoodAddMode.barcode) {
                    onBarcodeLockedTap();
                  }
                  return;
                }
                onChanged(foodMode);
              },
              borderRadius: BorderRadius.circular(12),
              child: Opacity(
                opacity: locked ? 0.55 : 1,
                child: Container(
                  width: 84,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: selected && !locked
                        ? context.accentColor.withValues(alpha: 0.15)
                        : AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected && !locked
                          ? context.accentColor
                          : AppColors.border,
                    ),
                  ),
                  child: Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(item.$2,
                              color: selected && !locked
                                  ? accent
                                  : AppColors.textMuted),
                          if (locked)
                            Positioned(
                              right: -6,
                              top: -4,
                              child: Icon(Icons.lock,
                                  size: 12, color: AppColors.textMuted),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.$3,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          height: 1.1,
                          color: selected && !locked
                              ? accent
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _FoodPhotoContextDialog extends StatefulWidget {
  final List<int> imageBytes;

  const _FoodPhotoContextDialog({required this.imageBytes});

  @override
  State<_FoodPhotoContextDialog> createState() =>
      _FoodPhotoContextDialogState();
}

class _FoodPhotoContextDialogState extends State<_FoodPhotoContextDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.foodPhotoContextTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: 160,
                  width: double.infinity,
                  child: Image.memory(
                    Uint8List.fromList(widget.imageBytes),
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.foodPhotoContextHint,
                style:
                    const TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                maxLines: 3,
                minLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: l10n.foodPhotoContextPlaceholder,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.cancel),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () =>
                        Navigator.pop(context, _controller.text.trim()),
                    style: FilledButton.styleFrom(
                      backgroundColor: context.accentColor,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(l10n.foodPhotoContextAnalyze),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
