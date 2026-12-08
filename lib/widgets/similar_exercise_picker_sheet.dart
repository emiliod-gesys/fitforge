import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/cloud_exercise_catalog.dart';
import '../core/subscription/subscription_features.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/exercise_picker_merge.dart';
import '../core/utils/exercise_smart_search.dart';
import '../core/utils/exercise_text_search.dart';
import '../core/utils/muscle_subcategory.dart';
import '../core/utils/similar_exercises.dart';
import '../l10n/l10n_extensions.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../providers/app_providers.dart';
import '../providers/cloud_exercise_search_notifier.dart';
import '../providers/recent_exercise_ids_provider.dart';
import 'cloud_exercise_load_more_footer.dart';
import 'exercise_card.dart';
import 'fitforge_loading_indicator.dart';
import 'smart_exercise_search_field.dart';

class SimilarExercisePickerSheet extends ConsumerWidget {
  final WorkoutExercise current;
  final Set<String> excludeExerciseIds;

  const SimilarExercisePickerSheet({
    super.key,
    required this.current,
    this.excludeExerciseIds = const {},
  });

  static Future<Exercise?> show(
    BuildContext context, {
    required WorkoutExercise current,
    Set<String> excludeExerciseIds = const {},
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
        builder: (_, __) => SimilarExercisePickerSheet(
          current: current,
          excludeExerciseIds: excludeExerciseIds,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final exercisesAsync = ref.watch(exercisesProvider);
    final isCloudExercise = CloudExerciseCatalogIds.isCloudId(current.exerciseId);
    final cloudSourceAsync = isCloudExercise
        ? ref.watch(cloudExerciseByIdProvider(current.exerciseId))
        : const AsyncValue<Exercise?>.data(null);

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.swapSimilar,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      current.exerciseName,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        Expanded(
          child: exercisesAsync.when(
            loading: () => const Center(child: FitForgeLoadingIndicator(size: 48)),
            error: (e, _) => Center(child: Text(l10n.errorGeneric('$e'))),
            data: (catalog) {
              if (isCloudExercise && cloudSourceAsync.isLoading) {
                return const Center(child: FitForgeLoadingIndicator(size: 48));
              }

              final bundledSource = SimilarExercises.findInCatalog(catalog, current.exerciseId);
              final source = bundledSource ?? cloudSourceAsync.valueOrNull;
              final primaryMuscleKey = MuscleSubcategory.keyOf(source);
              final primaryGroup = SimilarExercises.resolvePrimaryGroup(
                exerciseName: current.exerciseName,
                exerciseId: current.exerciseId,
                catalogMatch: source,
              );

              return _SimilarExerciseResults(
                catalog: catalog,
                current: current,
                excludeExerciseIds: excludeExerciseIds,
                primaryGroup: primaryGroup ?? '',
                primaryMuscleKey: primaryMuscleKey,
                sourceExercise: source,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SimilarExerciseResults extends ConsumerStatefulWidget {
  final List<Exercise> catalog;
  final WorkoutExercise current;
  final Set<String> excludeExerciseIds;
  final String primaryGroup;
  final String? primaryMuscleKey;
  final Exercise? sourceExercise;

  const _SimilarExerciseResults({
    required this.catalog,
    required this.current,
    required this.excludeExerciseIds,
    required this.primaryGroup,
    required this.primaryMuscleKey,
    required this.sourceExercise,
  });

  @override
  ConsumerState<_SimilarExerciseResults> createState() => _SimilarExerciseResultsState();
}

class _SimilarExerciseResultsState extends ConsumerState<_SimilarExerciseResults> {
  final _searchController = TextEditingController();
  final _smartController = TextEditingController();
  String _search = '';
  String _smartQuery = '';
  List<String> _smartIds = const [];
  String _smartCloudQuery = '';
  bool _smartLoading = false;
  bool _smartUsedModel = false;
  int _smartRequest = 0;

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
    final catalog = ref.read(exercisesProvider).valueOrNull ?? widget.catalog;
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

  Set<String> get _excludedIds => {
        widget.current.exerciseId,
        ...widget.excludeExerciseIds,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sourceCategory = widget.sourceExercise?.category ?? '';
    final hasSearch = _search.trim().isNotEmpty;
    final smartAllowed =
        ref.watch(profileProvider).valueOrNull?.subscriptionTier.hasSmartExerciseSearch ??
            false;
    final smartActive = _smartQuery.isNotEmpty && smartAllowed;
    final smartIntent = smartActive && !_smartUsedModel && !_smartLoading
        ? ExerciseSmartSearch.interpret(_smartQuery)
        : ExerciseSmartIntent.empty;
    final smartCloud = _smartUsedModel ? _smartCloudQuery : smartIntent.cloudQuery;

    final String? cloudKey;
    if (smartActive) {
      cloudKey = cloudExerciseCatalogNotifierKey(
        search: smartCloud,
        cloudDisabled: _smartLoading || smartCloud.trim().length < 2,
      );
    } else if (widget.primaryGroup.trim().isEmpty) {
      cloudKey = null;
    } else if (hasSearch) {
      cloudKey = cloudExerciseCatalogNotifierKey(
            search: _search,
            muscleFilter: widget.primaryGroup,
          ) ??
          SimilarExercises.cloudSearchQueryForPrimaryGroup(widget.primaryGroup);
    } else {
      cloudKey = SimilarExercises.cloudSearchQueryForPrimaryGroup(widget.primaryGroup);
    }

    final cloudState = cloudKey == null
        ? const CloudExerciseSearchState()
        : ref.watch(cloudExerciseSearchNotifierProvider(cloudKey));

    final List<Exercise> results;
    if (smartActive) {
      final bundled = filterBundledPickerExercises(
        exercises: widget.catalog,
        search: '',
        excludeExerciseIds: _excludedIds,
      );
      final cloud = filterCloudPickerExercises(
        exercises: cloudState.exercises,
        excludeExerciseIds: _excludedIds,
      );
      results = _smartLoading
          ? const <Exercise>[]
          : _smartUsedModel
              ? ExerciseSmartSearch.arrangeModelPicks(
                  bundled: bundled,
                  cloud: cloud,
                  ids: _smartIds,
                )
              : ExerciseSmartSearch.rank(
                  mergeBundledAndCloudExercises(bundled: bundled, cloud: cloud),
                  smartIntent,
                );
    } else if (hasSearch) {
      final bundledMatches = SimilarExercises.searchInPrimaryGroup(
        catalog: widget.catalog,
        primaryGroup: widget.primaryGroup,
        primaryMuscleKey: widget.primaryMuscleKey,
        search: _search,
        exerciseId: widget.current.exerciseId,
        excludeIds: widget.excludeExerciseIds,
      );
      final cloudMatches = SimilarExercises.filterCloudCandidates(
        cloud: cloudState.exercises,
        primaryGroup: widget.primaryGroup,
        primaryMuscleKey: widget.primaryMuscleKey,
        exerciseId: widget.current.exerciseId,
        excludeIds: widget.excludeExerciseIds,
        sourceCategory: sourceCategory,
      ).where((e) => exerciseMatchesTextFilter(e, _search)).toList();
      results = sortPickerExercises(
        exercises: ExerciseTextSearch.rank(
          mergeBundledAndCloudExercises(
            bundled: bundledMatches,
            cloud: cloudMatches,
          ),
          _search,
        ),
        recentIds: ref.watch(recentExerciseIdsProvider),
        search: _search,
      );
    } else {
      final bundledSimilar = SimilarExercises.find(
        exerciseName: widget.current.exerciseName,
        exerciseId: widget.current.exerciseId,
        catalog: widget.catalog,
        excludeIds: widget.excludeExerciseIds,
        primaryGroup: widget.primaryGroup.isEmpty ? null : widget.primaryGroup,
        sourceExercise: widget.sourceExercise,
      );
      final cloudSimilar = widget.primaryGroup.trim().isEmpty
          ? const <Exercise>[]
          : SimilarExercises.filterCloudCandidates(
              cloud: cloudState.exercises,
              primaryGroup: widget.primaryGroup,
              primaryMuscleKey: widget.primaryMuscleKey,
              exerciseId: widget.current.exerciseId,
              excludeIds: widget.excludeExerciseIds,
              sourceCategory: sourceCategory,
            );
      final similar = mergeBundledAndCloudExercises(
        bundled: bundledSimilar,
        cloud: cloudSimilar,
      );
      SimilarExercises.sortByRelevance(similar, sourceCategory: sourceCategory);
      results = sortPickerExercises(
        exercises: similar,
        recentIds: ref.watch(recentExerciseIdsProvider),
        search: _search,
      );
    }

    final showLoadMore = cloudKey != null && cloudState.hasMore;
    final waiting = _smartLoading || (smartActive && cloudState.isLoading);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSearchField(smartAllowed),
        CloudExerciseSearchStatus(
          isLoading: cloudState.isLoading,
          error: cloudState.error,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            _smartLoading
                ? l10n.smartExerciseSearching
                : smartActive
                    ? l10n.smartExerciseRecommendations
                    : l10n.exerciseCount(results.length),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
          ),
        ),
        Expanded(
          child: results.isEmpty
              ? Center(
                  child: waiting
                      ? const FitForgeLoadingIndicator(size: 36)
                      : Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            smartActive ? l10n.smartExerciseSearchEmpty : l10n.noSimilarFound,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.textMuted),
                          ),
                        ),
                )
              : ListView.builder(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: results.length + (showLoadMore ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (showLoadMore && i == results.length) {
                      final key = cloudKey;
                      if (key == null) return const SizedBox.shrink();
                      return CloudExerciseLoadMoreFooter(
                        isLoadingMore: cloudState.isLoadingMore,
                        onLoadMore: () => ref
                            .read(cloudExerciseSearchNotifierProvider(key).notifier)
                            .loadMore(),
                      );
                    }
                    final exercise = results[i];
                    return ExerciseCard(
                      exercise: exercise,
                      onTap: () {
                        ref.read(recentPickerExerciseIdsProvider.notifier).record(exercise.id);
                        Navigator.pop(context, exercise);
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSearchField(bool smartAllowed) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: l10n.searchExercises,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _search = '');
                      },
                    )
                  : null,
            ),
            onChanged: (value) => setState(() => _search = value),
          ),
          if (smartAllowed) ...[
            const SizedBox(height: 10),
            SmartExerciseSearchField(
              controller: _smartController,
              activeQuery: _smartQuery,
              label: l10n.smartExerciseSearchLabel,
              hint: l10n.smartExerciseSearchHint,
              onSubmit: _submitSmartSearch,
              onClear: _clearSmartSearch,
              busy: _smartLoading,
            ),
          ],
        ],
      ),
    );
  }
}
