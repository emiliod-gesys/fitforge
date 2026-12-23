import 'dart:io';

import '../core/constants/app_constants.dart';
import '../core/constants/exercise_catalog_source.dart';
import '../core/utils/exercise_catalog_visibility.dart';
import '../core/utils/exercise_matcher.dart';
import '../core/utils/exercise_text_search.dart';
import '../core/utils/ai_coach_catalog.dart';
import '../core/utils/exercise_picker_merge.dart';
import '../core/utils/muscle_inference.dart';
import '../core/utils/similar_exercises.dart';
import '../core/constants/cloud_exercise_catalog.dart';
import '../data/bundled_exercise_catalog.dart';
import '../data/cloud_exercise_catalog.dart';
import '../data/exercise_translation_store.dart';
import '../data/wger_exercise_catalog.dart';
import '../models/exercise.dart';
import 'custom_exercise_repository.dart';
import 'offline/cloud_exercise_cache_store.dart';
import 'offline/connectivity_service.dart';

class ExerciseMedia {
  final String? videoUrl;

  const ExerciseMedia({this.videoUrl});
}

/// Clave para resolver la imagen de un ejercicio en entrenos/rutinas.
class ExerciseImageLookup {
  final String exerciseId;
  final String exerciseName;

  const ExerciseImageLookup({
    required this.exerciseId,
    required this.exerciseName,
  });

  @override
  bool operator ==(Object other) {
    return other is ExerciseImageLookup &&
        other.exerciseId == exerciseId &&
        other.exerciseName == exerciseName;
  }

  @override
  int get hashCode => Object.hash(exerciseId, exerciseName);
}

class ExerciseService {
  ExerciseService({
    CloudExerciseCacheStore? cloudCacheStore,
    ConnectivityService? connectivity,
  }) : _cloudCatalog = CloudExerciseCatalog(
          cacheStore: cloudCacheStore,
          connectivity: connectivity,
        );

  final WgerExerciseCatalog _wgerCatalog = WgerExerciseCatalog();
  final CloudExerciseCatalog _cloudCatalog;

  CloudExerciseCatalog get cloudCatalog => _cloudCatalog;
  List<Exercise>? _fullCache;
  List<Exercise>? _cloudAllCache;
  String? _cloudAllLocale;
  final _mediaCache = <int, ExerciseMedia>{};
  String _preferredLanguage = 'es';
  ExerciseTranslationStore? _translationStore;
  CustomExerciseRepository? _customExerciseRepository;

  void setTranslationStore(ExerciseTranslationStore store) {
    _translationStore = store;
  }

  void setCustomExerciseRepository(CustomExerciseRepository repository) {
    _customExerciseRepository = repository;
  }

  void configure({required String language}) {
    if (_preferredLanguage != language) {
      _preferredLanguage = language;
      clearCache();
      _mediaCache.clear();
    }
  }

  /// Catálogo embebido, ejercicios propios y el catálogo extendido completo.
  Future<List<Exercise>> fetchCompleteCatalog() async {
    final bundled = await fetchExercises();
    final cloud = await _loadAllCloudExercises();
    final merged = mergeBundledAndCloudExercises(bundled: bundled, cloud: cloud);
    merged.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return merged;
  }

  Future<List<Exercise>> _loadAllCloudExercises() async {
    if (_cloudAllCache != null && _cloudAllLocale == _preferredLanguage) {
      return _cloudAllCache!;
    }
    try {
      await warmCloudExerciseCache();
      final cloud = await _cloudCatalog.fetchAll(locale: _preferredLanguage);
      _cloudAllCache = cloud;
      _cloudAllLocale = _preferredLanguage;
      return cloud;
    } catch (_) {
      return _cloudAllCache ?? const [];
    }
  }

  Future<List<Exercise>> fetchExercises({String? search, String? category}) async {
    final full = await _fetchFullExercises();
    var list = _filterFullList(full, search: search, category: category);
    return ExerciseCatalogVisibility.filterBrowsable(list);
  }

  /// Catálogo extendido en Supabase (búsqueda bajo demanda, no embebido).
  Future<List<Exercise>> searchCloudExercises(
    String query, {
    int limit = CloudExerciseCatalogIds.pageSize,
    int offset = 0,
  }) {
    return _cloudCatalog.search(
      query: query,
      locale: _preferredLanguage,
      limit: limit,
      offset: offset,
    );
  }

  Future<List<Exercise>> browseCloudExercises({
    int limit = CloudExerciseCatalogIds.pageSize,
    int offset = 0,
  }) {
    return _cloudCatalog.browse(
      locale: _preferredLanguage,
      limit: limit,
      offset: offset,
    );
  }

  /// Catálogo embebido + ejercicios cloud relevantes para generación con AI Coach.
  Future<List<Exercise>> fetchAiCoachCatalog({
    List<String> targetMuscles = const [],
    int maxCloudExercises = AiCoachCatalog.maxCloudExercises,
  }) async {
    final bundled = await fetchExercises();
    final muscles = AiCoachCatalog.musclesToQuery(targetMuscles);
    final perMuscleLimit = (maxCloudExercises / muscles.length).ceil().clamp(40, 120);

    final cloud = <Exercise>[];
    final seen = <String>{};

    for (final muscle in muscles) {
      var addedForMuscle = 0;
      final query = SimilarExercises.cloudSearchQueryForPrimaryGroup(muscle);
      var offset = 0;

      while (addedForMuscle < perMuscleLimit && cloud.length < maxCloudExercises) {
        final page = await searchCloudExercises(
          query,
          limit: AiCoachCatalog.cloudPageSize,
          offset: offset,
        );
        if (page.isEmpty) break;

        for (final exercise in page) {
          if (seen.contains(exercise.id)) continue;
          if (!MuscleInference.matchesMuscleGroup(
            exercise: exercise,
            muscleGroup: muscle,
          )) {
            continue;
          }
          seen.add(exercise.id);
          cloud.add(exercise);
          addedForMuscle++;
          if (addedForMuscle >= perMuscleLimit || cloud.length >= maxCloudExercises) break;
        }

        if (page.length < AiCoachCatalog.cloudPageSize) break;
        offset += page.length;
      }
    }

    final merged = mergeBundledAndCloudExercises(bundled: bundled, cloud: cloud);
    merged.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return merged;
  }

  Future<Exercise?> getCloudExerciseById(String catalogId) {
    return _cloudCatalog.getById(catalogId: catalogId, locale: _preferredLanguage);
  }

  Future<void> warmCloudExerciseCache() => _cloudCatalog.warmFromLocalStore();

  /// Catálogo completo en memoria + ejercicios wger resueltos bajo demanda (entrenos antiguos).
  Future<List<Exercise>> fetchFullExercises() async {
    await _fetchFullExercises();
    return [...?_fullCache, ..._wgerCatalog.onDemandExercises];
  }

  Future<List<Exercise>> _fetchFullExercises() async {
    if (_fullCache != null) {
      return _withFreshUserCustom(_fullCache!);
    }

    final List<Exercise> catalog;
    switch (AppConstants.exerciseCatalogSource) {
      case ExerciseCatalogSource.bundled:
        catalog = await BundledExerciseCatalog.load(locale: _preferredLanguage);
      case ExerciseCatalogSource.wger:
        catalog = await _wgerCatalog.fetchCatalog(
          locale: _preferredLanguage,
          translationStore: _translationStore,
          illustratedOnly: AppConstants.catalogRequireVisualMedia,
        );
    }

    final merged = List<Exercise>.from(catalog);
    merged.addAll(await _loadUserCustomExercises());
    merged.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    _fullCache = merged;
    return merged;
  }

  Future<Exercise?> _resolveLegacyWgerExercise(int wgerId) {
    return _wgerCatalog.resolveById(
      wgerId,
      locale: _preferredLanguage,
      translationStore: _translationStore,
    );
  }

  List<Exercise> _filterFullList(
    List<Exercise> full, {
    String? search,
    String? category,
  }) {
    return full.where((exercise) {
      if (search != null &&
          !ExerciseTextSearch.matchesExercise(exercise, search)) {
        return false;
      }
      if (category != null && exercise.category != category) return false;
      return true;
    }).toList();
  }

  Future<List<Exercise>> _loadUserCustomExercises() async {
    final repo = _customExerciseRepository;
    if (repo == null) return [];
    final custom = await repo.loadAll();
    return custom.map((c) => c.toExercise()).toList();
  }

  Future<List<Exercise>> _withFreshUserCustom(List<Exercise> base) async {
    final userCustom = await _loadUserCustomExercises();
    final catalog = base.where((e) => !e.isUserCustom).toList();
    catalog.addAll(userCustom);
    catalog.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    _fullCache = catalog;
    return catalog;
  }

  String? _localImageIfExists(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return null;
    final file = File(path);
    return file.existsSync() ? path : null;
  }

  Future<ExerciseMedia> fetchExerciseMedia(int wgerId) async {
    if (wgerId < 0) return const ExerciseMedia();
    if (_mediaCache.containsKey(wgerId)) return _mediaCache[wgerId]!;

    final videoUrl = await _wgerCatalog.fetchVideoUrl(wgerId);
    final media = ExerciseMedia(videoUrl: videoUrl);
    _mediaCache[wgerId] = media;
    return media;
  }

  Exercise? findInCatalog({
    required String exerciseId,
    required String exerciseName,
    required List<Exercise> catalog,
  }) {
    if (CloudExerciseCatalogIds.isCloudId(exerciseId)) {
      return _cloudCatalog.getCached(exerciseId);
    }

    for (final e in catalog) {
      if (e.id == exerciseId) return e;
    }

    final parsed = int.tryParse(exerciseId);
    if (parsed != null) {
      for (final e in catalog) {
        if (e.wgerId == parsed) return e;
      }
    }

    for (final e in catalog) {
      if (e.matchesName(exerciseName) || e.matchesName(exerciseId)) return e;
    }

    return ExerciseMatcher.findBest(exerciseName, catalog) ??
        ExerciseMatcher.findBest(exerciseId, catalog);
  }

  /// Prioridad de imagen en UI:
  /// 1. URL del catálogo · 2. maniquí por categoría · 3. isotipo FitForge.
  Future<String?> resolveImageUrl(ExerciseImageLookup lookup) async {
    if (CloudExerciseCatalogIds.isCloudId(lookup.exerciseId)) {
      final cloud = await getCloudExerciseById(lookup.exerciseId);
      if (cloud != null) {
        final gif = cloud.videoUrl;
        if (gif != null && gif.isNotEmpty) return gif;
        final image = cloud.imageUrl;
        if (image != null && image.isNotEmpty) return image;
      }
    }

    final catalog = await fetchFullExercises();
    var match = findInCatalog(
      exerciseId: lookup.exerciseId,
      exerciseName: lookup.exerciseName,
      catalog: catalog,
    );

    if (match == null) {
      final wgerId = int.tryParse(lookup.exerciseId);
      if (wgerId != null) {
        match = await _resolveLegacyWgerExercise(wgerId);
      }
    }
    if (match == null) return null;

    if (CustomExerciseRepository.isCustomExerciseId(lookup.exerciseId)) {
      return _localImageIfExists(match.imageUrl);
    }

    final catalogUrl = match.imageUrl;
    if (catalogUrl != null && catalogUrl.isNotEmpty) return catalogUrl;

    return null;
  }

  Future<Exercise?> getExerciseById(int wgerId) async {
    final exercises = await fetchFullExercises();
    try {
      return exercises.firstWhere((e) => e.wgerId == wgerId);
    } catch (_) {
      return _resolveLegacyWgerExercise(wgerId);
    }
  }

  Future<Exercise?> getExerciseByCatalogId(String catalogId) async {
    if (CloudExerciseCatalogIds.isCloudId(catalogId)) {
      return getCloudExerciseById(catalogId);
    }

    final exercises = await fetchFullExercises();
    try {
      return exercises.firstWhere((e) => e.catalogId == catalogId);
    } catch (_) {
      return null;
    }
  }

  String localizedName({
    required String exerciseId,
    required String fallback,
  }) {
    if (CloudExerciseCatalogIds.isCloudId(exerciseId)) {
      final cached = _cloudCatalog.getCached(exerciseId);
      if (cached != null) return cached.name;
      return fallback;
    }

    final store = _translationStore;
    if (store != null && store.isLoaded) {
      final fromStore = store.resolveName(
        exerciseId: exerciseId,
        fallback: fallback,
        locale: _preferredLanguage,
      );
      if (fromStore != fallback) return fromStore;
    }

    final catalog = _fullCache;
    if (catalog != null) {
      final match = findInCatalog(
        exerciseId: exerciseId,
        exerciseName: fallback,
        catalog: [...catalog, ..._wgerCatalog.onDemandExercises],
      );
      if (match != null) return match.name;
    }

    final wgerId = int.tryParse(exerciseId);
    if (wgerId != null) {
      for (final e in _wgerCatalog.onDemandExercises) {
        if (e.wgerId == wgerId) return e.name;
      }
    }

    return fallback;
  }

  List<String> getCategories(List<Exercise> exercises) {
    return exercises.map((e) => e.category).toSet().toList()..sort();
  }

  void clearCache() {
    _fullCache = null;
    _cloudAllCache = null;
    _cloudAllLocale = null;
    BundledExerciseCatalog.clearCache();
    _wgerCatalog.clearCache();
    _cloudCatalog.clearCache();
  }
}
