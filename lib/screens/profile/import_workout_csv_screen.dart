import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/imported_exercise_alignment.dart';
import '../../core/utils/workout_csv_importer.dart';
import '../../models/exercise.dart';
import '../../providers/app_providers.dart';
import '../../services/supabase_service.dart';
import '../../widgets/ff/ff_surface.dart';
import '../../widgets/fitforge_app_bar.dart';

class ImportWorkoutCsvScreen extends ConsumerStatefulWidget {
  const ImportWorkoutCsvScreen({super.key});

  @override
  ConsumerState<ImportWorkoutCsvScreen> createState() =>
      _ImportWorkoutCsvScreenState();
}

class _ImportWorkoutCsvScreenState
    extends ConsumerState<ImportWorkoutCsvScreen> {
  final _csvController = TextEditingController();
  final _pathController = TextEditingController();
  ImportedWorkoutPreview? _preview;
  List<Exercise> _catalog = const [];
  bool _importing = false;
  bool _confirming = false;
  bool _aligning = false;
  int _done = 0;
  int _total = 0;
  int _alignGeneration = 0;
  final Set<String> _askedNames = {};
  Timer? _alignTimer;
  Future<void>? _alignFuture;

  @override
  void dispose() {
    _alignTimer?.cancel();
    _csvController.dispose();
    _pathController.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) return;
    _csvController.text = text;
    await _analyzeCsv(text);
  }

  Future<void> _loadFromFilePath() async {
    if (kIsWeb) return;
    final path = _pathController.text.trim();
    if (path.isEmpty) return;
    try {
      final file = File(path);
      if (!await file.exists()) return;
      final content = await file.readAsString();
      _csvController.text = content;
      await _analyzeCsv(content);
    } catch (_) {}
  }

  Future<void> _analyzeCsv(String content) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;
    final catalog = await ref.read(exercisesProvider.future);
    final preview = WorkoutCsvImporter.parseCsv(
      csvContent: content,
      catalog: catalog,
      userId: userId,
    );
    if (!mounted) return;
    _alignTimer?.cancel();
    final generation = ++_alignGeneration;
    final names = ImportedExerciseAlignment.unmatchedNames(preview);
    setState(() {
      _catalog = catalog;
      _preview = preview;
      _aligning = false;
    });
    _askedNames.clear();
    if (names.isEmpty) return;
    _alignTimer = Timer(const Duration(milliseconds: 700), () {
      _alignFuture = _alignNames(preview, names, generation);
    });
  }

  Future<void> _alignNames(
    ImportedWorkoutPreview preview,
    List<String> names,
    int generation,
  ) async {
    if (!mounted || generation != _alignGeneration) return;
    _askedNames.addAll(names);
    setState(() => _aligning = true);
    try {
      final matches = await ref.read(aiCoachServiceProvider).alignImportedExercises(
            names: names,
            catalog: _catalog,
          );
      if (!mounted || generation != _alignGeneration) return;
      setState(() {
        _preview = ImportedExerciseAlignment.apply(
          preview: preview,
          catalog: _catalog,
          nameToId: matches,
        );
        _aligning = false;
      });
    } catch (_) {
      if (mounted && generation == _alignGeneration) {
        setState(() => _aligning = false);
      }
    }
  }

  Future<void> _finishAlignment() async {
    _alignTimer?.cancel();
    final pending = _alignFuture;
    if (pending != null) await pending;
    final preview = _preview;
    if (preview == null) return;
    final names = ImportedExerciseAlignment.unmatchedNames(preview)
        .where((name) => !_askedNames.contains(name))
        .toList();
    if (names.isEmpty) return;
    final generation = ++_alignGeneration;
    _alignFuture = _alignNames(preview, names, generation);
    await _alignFuture;
  }

  Future<void> _confirmImport() async {
    final preview = _preview;
    if (preview == null || preview.workouts.isEmpty || _importing || _confirming) {
      return;
    }
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    _confirming = true;
    await _finishAlignment();
    final ready = _preview;
    if (ready == null || ready.workouts.isEmpty || !mounted) {
      _confirming = false;
      return;
    }

    setState(() {
      _importing = true;
      _done = 0;
      _total = ready.workouts.length;
    });

    try {
      final importedCount = await ref
          .read(workoutServiceProvider)
          .importHistoricalWorkouts(
            ready.workouts,
            onProgress: (done, total) {
              if (mounted) {
                setState(() {
                  _done = done;
                  _total = total;
                });
              }
            },
          );

      ref.invalidate(workoutsProvider);
      ref.invalidate(recentWorkoutsProvider);
      ref.invalidate(workoutHistoryProvider);
      ref.invalidate(completedWorkoutDatesProvider);
      ref.invalidate(workoutWeeklyStatsProvider);
      ref.invalidate(personalRecordsProvider);
      ref.invalidate(milestoneTotalsProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEn
                ? '$importedCount workouts imported into FORGEN!'
                : '¡$importedCount entrenos importados a FORGEN!',
          ),
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    } finally {
      _confirming = false;
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final accent = context.accentColor;
    final preview = _preview;

    return Scaffold(
      appBar: FitForgeAppBar(
        title: isEn ? 'Import Hevy / Strong CSV' : 'Importar CSV (Hevy / Strong)',
      ),
      body: ListView(
        padding: AppTokens.pagePaddingWithBottomInset(context),
        children: [
          FfSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEn
                      ? 'Bring your entire lifting history in seconds'
                      : 'Trae todo tu historial de pesas en segundos',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  isEn
                      ? 'Export your workout CSV from Hevy or Strong, copy or paste its contents below, and FORGEN will populate your Yearly Consistency Calendar, PRs, and Muscle Ranks automatically.'
                      : 'Exporta tu archivo CSV desde Hevy o Strong, pega su contenido aquí y FORGEN encenderá al instante tu calendario anual de constancia, tus PRs y tus rangos musculares.',
                  style: const TextStyle(color: AppColors.textMuted, height: 1.4),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _importing ? null : _pasteFromClipboard,
                        icon: Icon(Icons.content_paste_rounded, color: accent),
                        label: Text(
                          isEn ? 'Paste CSV from clipboard' : 'Pegar CSV del portapapeles',
                        ),
                      ),
                    ),
                  ],
                ),
                if (!kIsWeb) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _pathController,
                          enabled: !_importing,
                          decoration: InputDecoration(
                            hintText: isEn
                                ? 'Or local .csv file path...'
                                : 'O ruta local al archivo .csv...',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.tonal(
                        onPressed: _importing ? null : _loadFromFilePath,
                        child: Text(isEn ? 'Load' : 'Leer'),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: _csvController,
                  enabled: !_importing,
                  minLines: 5,
                  maxLines: 9,
                  onChanged: (v) {
                    if (v.trim().length > 25) {
                      _analyzeCsv(v);
                    }
                  },
                  decoration: InputDecoration(
                    hintText: isEn
                        ? 'title,start_time,end_time,exercise_title,weight_kg,reps...'
                        : 'title,start_time,end_time,exercise_title,weight_kg,reps...',
                  ),
                ),
              ],
            ),
          ),
          if (preview != null) ...[
            const SizedBox(height: 16),
            FfSurface(
              selected: preview.workouts.isNotEmpty,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    preview.workouts.isEmpty
                        ? (isEn
                            ? 'No valid Hevy or Strong rows detected yet.'
                            : 'Aún no se detectaron filas válidas de Hevy o Strong.')
                        : (isEn
                            ? 'Detected ${preview.sourceFormat.toUpperCase()}: ${preview.workouts.length} workouts · ${preview.totalSets} sets'
                            : 'Formato ${preview.sourceFormat.toUpperCase()} detectado: ${preview.workouts.length} entrenos · ${preview.totalSets} series'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  if (_aligning) ...[
                    const SizedBox(height: 10),
                    Text(
                      isEn
                          ? 'Matching exercise names to the catalog…'
                          : 'Encajando los nombres con el catálogo…',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                    ),
                  ],
                  if (_importing) ...[
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: _total > 0 ? _done / _total : null,
                      color: accent,
                      backgroundColor: AppColors.border,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$_done / $_total',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                  ] else if (preview.workouts.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: _confirmImport,
                      icon: const Icon(Icons.upload_rounded),
                      label: Text(
                        isEn
                            ? 'Import ${preview.workouts.length} workouts now'
                            : 'Importar ${preview.workouts.length} entrenos ahora',
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
