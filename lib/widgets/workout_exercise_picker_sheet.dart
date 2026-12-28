import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_constants.dart';
import '../core/subscription/subscription_features.dart';
import '../core/utils/exercise_picker_merge.dart';
import '../core/utils/exercise_smart_search.dart';
import '../core/theme/app_colors.dart';
import '../core/workout/gym_equipment_profile.dart';
import '../l10n/l10n_extensions.dart';
import '../models/exercise.dart';
import '../providers/app_providers.dart';
import '../providers/cloud_exercise_search_notifier.dart';
import '../providers/recent_exercise_ids_provider.dart';
import 'cloud_exercise_load_more_footer.dart';
import 'create_custom_exercise_sheet.dart';
import 'exercise_card.dart';
import 'smart_exercise_search_field.dart';
import 'fitforge_loading_indicator.dart';
import 'muscle_filter_chip.dart';

class WorkoutExercisePickerSheet extends ConsumerStatefulWidget {
  final Set<String> excludeExerciseIds;
  final String? title;
  final bool showCreate;
  final String initialSearch;
  final String? initialMuscle;

  const WorkoutExercisePickerSheet({
    super.key,
    this.excludeExerciseIds = const {},
    this.title,
    this.showCreate = true,
    this.initialSearch = '',
    this.initialMuscle,
  });

  static Future<Exercise?> show(
    BuildContext context, {
    Set<String> excludeExerciseIds = const {},
    String? title,
    bool showCreate = true,
    String initialSearch = '',
    String? initialMuscle,
  }) {
    return showModalBottomSheet<Exercise>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, __) => WorkoutExercisePickerSheet(
          excludeExerciseIds: excludeExerciseIds,
          title: title,
          showCreate: showCreate,
          initialSearch: initialSearch,
          initialMuscle: initialMuscle,
        ),
      ),
    );
  }

  @override
  ConsumerState<WorkoutExercisePickerSheet> createState() => _WorkoutExercisePickerSheetState();
}

class _WorkoutExercisePickerSheetState extends ConsumerState<WorkoutExercisePickerSheet> {
  late final TextEditingController _searchController;
  final _smartController = TextEditingController();
  late String _search;
  String _smartQuery = '';
  List<String> _smartIds = const [];
  String _smartCloudQuery = '';
  bool _smartLoading = false;
  bool _smartUsedModel = false;
  int _smartRequest = 0;
  String? _muscleFilter;
  bool _customOnly = false;
  QuickEquipmentFilter _equipmentFilter = QuickEquipmentFilter.all;

  @override
  void initState() {
    super.initState();
    _search = widget.initialSearch;
    _muscleFilter = widget.initialMuscle;
    _searchController = TextEditingController(text: _search);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _smartController.dispose();
    super.dispose();
  }

  Future<void> _submitSmartSearch(String value) async {
    final query = value.trim();
    if (query.isEmpty || _smartLoading) return;
    final request = ++_smartRequest;
    setState(() {
      _smartQuery = query;
      _smartIds = const [];
      _smartCloudQuery = '';
      _smartLoading = true;
      _smartUsedModel = false;
    });
    final catalog = ref.read(exercisesProvider).valueOrNull ?? const <Exercise>[];
    try {
      final pick = await ref.read(aiCoachServiceProvider).searchExercises(
            query: query,
            catalog: catalog,
          );
      if (!mounted || request != _smartRequest) return;
      if (pick.isEmpty) {
        setState(() => _smartLoading = false);
        return;
      }
      setState(() {
        _smartLoading = false;
        _smartUsedModel = true;
        _smartIds = pick.ids;
        _smartCloudQuery = pick.cloudQuery;
      });
    } catch (_) {
      if (!mounted || request != _smartRequest) return;
      setState(() => _smartLoading = false);
    }
  }

  void _clearSmartSearch() {
    _smartRequest++;
    _smartController.clear();
    setState(() {
      _smartQuery = '';
      _smartIds = const [];
      _smartCloudQuery = '';
      _smartLoading = false;
      _smartUsedModel = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final exercisesAsync = ref.watch(exercisesProvider);
    final smartAllowed =
        ref.watch(profileProvider).valueOrNull?.subscriptionTier.hasSmartExerciseSearch ??
            false;
    final smartActive = _smartQuery.isNotEmpty && smartAllowed;
    final smartIntent = smartActive && !_smartUsedModel && !_smartLoading
        ? ExerciseSmartSearch.interpret(_smartQuery)
        : ExerciseSmartIntent.empty;
    final smartCloud = _smartUsedModel ? _smartCloudQuery : smartIntent.cloudQuery;
    final cloudKey = cloudExerciseCatalogNotifierKey(
      search: smartActive ? smartCloud : _search,
      muscleFilter: smartActive ? null : _muscleFilter,
      cloudDisabled: smartActive ? _smartLoading || smartCloud.trim().length < 2 : _customOnly,
    );
    final cloudState = cloudKey != null
        ? ref.watch(cloudExerciseSearchNotifierProvider(cloudKey))
        : const CloudExerciseSearchState();
    final showCloudLoadMore = cloudKey != null && cloudState.hasMore && !_customOnly;

    return Column(
      children: [
        const SizedBox(height: 8),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.border,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.title ?? l10n.addExercise,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.showCreate) ...[
                OutlinedButton.icon(
                  onPressed: () => openCreateCustomExerciseSheet(context, ref),
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: Text(l10n.createCustomExercise),
                ),
                const SizedBox(height: 8),
              ],
              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.searchExercises,
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => _search = v),
              ),
              if (smartAllowed) ...[
                const SizedBox(height: 10),
                SmartExerciseSearchField(
                  controller: _smartController,
                  activeQuery: _smartQuery,
                  label: l10n.smartExerciseSearchLabel,
                  hint: l10n.smartExerciseSearchHint,
                  onSubmit: (value) => _submitSmartSearch(value),
                  onClear: _clearSmartSearch,
                  busy: _smartLoading,
                ),
              ],
              if (cloudKey == null && !smartActive) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.cloudCatalogSearchHint,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                ),
              ],
              CloudExerciseSearchStatus(
                isLoading: cloudState.isLoading,
                error: cloudState.error,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        exercisesAsync.when(
          loading: () => const Expanded(child: Center(child: FitForgeLoadingIndicator(size: 48))),
          error: (e, _) => Expanded(child: Center(child: Text(l10n.errorGeneric('$e')))),
          data: (exercises) {
            final filteredBundled = filterBundledPickerExercises(
              exercises: exercises,
              search: smartActive ? '' : _search,
              muscleFilter: smartActive ? null : _muscleFilter,
              customOnly: !smartActive && _customOnly,
              excludeExerciseIds: widget.excludeExerciseIds,
            );
            final filteredCloud = filterCloudPickerExercises(
              exercises: cloudState.exercises,
              search: smartActive ? '' : _search,
              muscleFilter: smartActive ? null : _muscleFilter,
              customOnly: !smartActive && _customOnly,
              excludeExerciseIds: widget.excludeExerciseIds,
            );
            final merged = mergeBundledAndCloudExercises(
              bundled: filteredBundled,
              cloud: filteredCloud,
            ).where((ex) => smartActive || _equipmentFilter.matches(ex)).toList();
            final filtered = _smartLoading
                ? const <Exercise>[]
                : smartActive && _smartUsedModel
                    ? ExerciseSmartSearch.arrangeModelPicks(
                        bundled: filteredBundled,
                        cloud: filteredCloud,
                        ids: _smartIds,
                      )
                    : smartActive
                        ? ExerciseSmartSearch.rank(merged, smartIntent)
                        : sortPickerExercises(
                    exercises: merged,
                    recentIds: ref.watch(recentExerciseIdsProvider),
                    search: _search,
                  );

            return Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      _smartLoading
                          ? l10n.smartExerciseSearching
                          : smartActive
                              ? l10n.smartExerciseRecommendations
                              : l10n.exerciseCount(filtered.length),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        for (final eq in QuickEquipmentFilter.values)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(
                                eq.label(
                                  Localizations.localeOf(context).languageCode,
                                ),
                              ),
                              selected: _equipmentFilter == eq,
                              onSelected: (_) =>
                                  setState(() => _equipmentFilter = eq),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 64,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        FilterChip(
                          label: Text(l10n.all),
                          selected: _muscleFilter == null && !_customOnly,
                          onSelected: (_) => setState(() {
                            _muscleFilter = null;
                            _customOnly = false;
                          }),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: FilterChip(
                            label: Text(l10n.myCustomExercises),
                            selected: _customOnly,
                            onSelected: (selected) => setState(() {
                              _customOnly = selected;
                              if (selected) _muscleFilter = null;
                            }),
                          ),
                        ),
                        ...AppConstants.muscleGroups.map(
                          (muscle) => Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: MuscleFilterChip(
                              muscle: muscle,
                              label: l10n.muscleLabel(muscle),
                              selected: _muscleFilter == muscle,
                              onSelected: (selected) => setState(() {
                                _muscleFilter = selected ? muscle : null;
                                if (selected) _customOnly = false;
                              }),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: _smartLoading || (smartActive && cloudState.isLoading)
                                ? const FitForgeLoadingIndicator(size: 36)
                                : Text(
                                    smartActive
                                        ? l10n.smartExerciseSearchEmpty
                                        : l10n.noResults,
                                    style: const TextStyle(color: AppColors.textMuted),
                                  ),
                          )
                        : ListView.builder(
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            itemCount: filtered.length + (showCloudLoadMore ? 1 : 0),
                            itemBuilder: (_, i) {
                              if (showCloudLoadMore && i == filtered.length) {
                                return CloudExerciseLoadMoreFooter(
                                  isLoadingMore: cloudState.isLoadingMore,
                                  onLoadMore: () => ref
                                      .read(cloudExerciseSearchNotifierProvider(cloudKey).notifier)
                                      .loadMore(),
                                );
                              }
                              final exercise = filtered[i];
                              return ExerciseCard(
                                exercise: exercise,
                                onTap: () {
                                  ref
                                      .read(recentPickerExerciseIdsProvider.notifier)
                                      .record(exercise.id);
                                  Navigator.pop(context, exercise);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
