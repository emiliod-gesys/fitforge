import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../core/subscription/plan_upgrade.dart';
import '../../core/subscription/subscription_features.dart';
import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/unit_converter.dart';
import '../../models/profile.dart';
import '../../providers/app_providers.dart';
import '../../services/supabase_service.dart';
import '../ff/ff_ai_thinking_stage.dart';

class ProgressPhotoEntry {
  final String id;
  final DateTime takenAt;
  final String localPath;
  final double? weightKg;
  final Map<String, dynamic>? aiSummary;

  const ProgressPhotoEntry({
    required this.id,
    required this.takenAt,
    required this.localPath,
    this.weightKg,
    this.aiSummary,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'taken_at': takenAt.toIso8601String(),
        'local_path': localPath,
        'weight_kg': weightKg,
        'ai_summary': aiSummary,
      };

  factory ProgressPhotoEntry.fromJson(Map<String, dynamic> json) {
    return ProgressPhotoEntry(
      id: json['id'] as String? ?? '',
      takenAt: DateTime.tryParse(json['taken_at'] as String? ?? '') ?? DateTime.now(),
      localPath: json['local_path'] as String? ?? '',
      weightKg: (json['weight_kg'] as num?)?.toDouble(),
      aiSummary: json['ai_summary'] is Map
          ? Map<String, dynamic>.from(json['ai_summary'] as Map)
          : null,
    );
  }
}

class ProgressPhotoCompareCard extends ConsumerStatefulWidget {
  final String unitSystem;

  const ProgressPhotoCompareCard({
    super.key,
    required this.unitSystem,
  });

  @override
  ConsumerState<ProgressPhotoCompareCard> createState() =>
      _ProgressPhotoCompareCardState();
}

class _ProgressPhotoCompareCardState
    extends ConsumerState<ProgressPhotoCompareCard> {
  final _picker = ImagePicker();
  List<ProgressPhotoEntry> _photos = const [];
  bool _analyzing = false;

  String _prefsKey(String userId) => 'forgen_progress_photos_v1_$userId';

  @override
  void initState() {
    super.initState();
    unawaited(_loadPhotos());
  }

  Future<void> _loadPhotos() async {
    final uid = SupabaseService.currentUser?.id;
    if (uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey(uid));
    if (raw == null || raw.isEmpty) return;
    try {
      final list = (jsonDecode(raw) as List)
          .whereType<Map>()
          .map((m) => ProgressPhotoEntry.fromJson(Map<String, dynamic>.from(m)))
          .where((p) => p.localPath.isNotEmpty)
          .toList()
        ..sort((a, b) => a.takenAt.compareTo(b.takenAt));
      if (mounted) setState(() => _photos = list);
    } catch (_) {}
  }

  Future<void> _savePhotos(List<ProgressPhotoEntry> next) async {
    final uid = SupabaseService.currentUser?.id;
    if (uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsKey(uid),
      jsonEncode(next.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _addPhoto(ImageSource source) async {
    if (kIsWeb) return;
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 84,
      maxWidth: 1440,
    );
    if (picked == null) return;

    final dir = await getApplicationDocumentsDirectory();
    final id = const Uuid().v4();
    final destPath = '${dir.path}/progress_$id.jpg';
    await File(picked.path).copy(destPath);

    final profile = ref.read(profileProvider).valueOrNull;
    final snapshots = ref.read(bodyMetricSnapshotsProvider).valueOrNull;
    final currentWeight = snapshots?['weight']?.valueKg ?? profile?.bodyWeight;

    final entry = ProgressPhotoEntry(
      id: id,
      takenAt: DateTime.now(),
      localPath: destPath,
      weightKg: currentWeight,
    );
    final next = [..._photos, entry]..sort((a, b) => a.takenAt.compareTo(b.takenAt));
    setState(() => _photos = next);
    await _savePhotos(next);

    final uid = SupabaseService.currentUser?.id;
    if (uid != null) {
      try {
        await SupabaseService.client.from('progress_photos').insert({
          'id': id,
          'user_id': uid,
          'taken_at': entry.takenAt.toUtc().toIso8601String(),
          'local_path': destPath,
          'weight_kg': currentWeight,
        });
      } catch (_) {}
    }
  }

  Future<void> _runAiBodyScan() async {
    if (_photos.isEmpty || _analyzing || kIsWeb) return;
    final profile = ref.read(profileProvider).valueOrNull;
    final tier = profile?.subscriptionTier ?? SubscriptionTier.free;
    if (!tier.hasFoodPhotoAi) {
      await PlanUpgrade.openPlan(context);
      return;
    }

    final latest = _photos.last;
    final file = File(latest.localPath);
    if (!await file.exists()) return;

    setState(() => _analyzing = true);
    try {
      final bytes = await file.readAsBytes();
      final lang = Localizations.localeOf(context).languageCode;
      final result = await ref
          .read(aiCoachServiceProvider)
          .analyzeBodyProgressPhoto(
            imageBytes: bytes,
            profile: profile,
            languageCode: lang,
          );
      if (result != null && mounted) {
        final updated = ProgressPhotoEntry(
          id: latest.id,
          takenAt: latest.takenAt,
          localPath: latest.localPath,
          weightKg: latest.weightKg,
          aiSummary: result,
        );
        final next = [
          ..._photos.sublist(0, _photos.length - 1),
          updated,
        ];
        setState(() => _photos = next);
        await _savePhotos(next);
      }
    } catch (_) {
      // Mantiene estado previo sin romper UI.
    } finally {
      if (mounted) setState(() => _analyzing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return const SizedBox.shrink();
    final lang = Localizations.localeOf(context).languageCode;
    final isEn = lang == 'en';
    final accent = context.accentColor;

    final first = _photos.isNotEmpty ? _photos.first : null;
    final latest = _photos.length >= 2 ? _photos.last : first;
    final latestAi = _photos.isNotEmpty ? _photos.last.aiSummary : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn ? 'Physique Check & AI Body Scan' : 'Comparador físico y Escaneo IA',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isEn
                          ? 'Before vs After side-by-side + GPT-4o muscle balance'
                          : 'Antes vs Después lado a lado + diagnóstico muscular IA',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: isEn ? 'Add photo' : 'Agregar foto',
                onPressed: () => _addPhoto(ImageSource.gallery),
                icon: const Icon(Icons.add_a_photo_outlined, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_photos.isEmpty)
            OutlinedButton.icon(
              onPressed: () => _addPhoto(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(
                isEn ? 'Upload your Day 1 physique photo' : 'Subir primera foto de progreso',
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: _PhotoSlot(
                    label: isEn ? 'Start' : 'Inicio',
                    entry: first!,
                    unitSystem: widget.unitSystem,
                    lang: lang,
                  ),
                ),
                if (_photos.length >= 2 && latest != null) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PhotoSlot(
                      label: isEn ? 'Current' : 'Actual',
                      entry: latest,
                      unitSystem: widget.unitSystem,
                      lang: lang,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            if (_analyzing)
              FfAiThinkingStage(
                compact: true,
                stages: isEn
                    ? const [
                        'Analyzing muscle proportions with GPT-4o Vision...',
                        'Detecting strong & priority muscle groups...',
                      ]
                    : const [
                        'Analizando proporciones musculares con GPT-4o Visión...',
                        'Detectando puntos fuertes y grupos por priorizar...',
                      ],
              )
            else
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: _runAiBodyScan,
                  icon: Icon(Icons.auto_awesome_rounded, size: 18, color: accent),
                  label: Text(
                    isEn ? 'Run AI Body Scan' : 'Analizar físico con IA',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            if (latestAi != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.cardElevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accent.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (latestAi['summary'] != null)
                      Text(
                        '${latestAi['summary']}',
                        style: const TextStyle(fontSize: 13, height: 1.4),
                      ),
                    if (latestAi['training_tip'] != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        '${latestAi['training_tip']}',
                        style: TextStyle(
                          color: accent,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _PhotoSlot extends StatelessWidget {
  final String label;
  final ProgressPhotoEntry entry;
  final String unitSystem;
  final String lang;

  const _PhotoSlot({
    required this.label,
    required this.entry,
    required this.unitSystem,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('d MMM yyyy', lang).format(entry.takenAt);
    final weightStr = entry.weightKg != null
        ? ' · ${UnitConverter.formatMass(entry.weightKg, unitSystem)}'
        : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 0.78,
            child: Image.file(
              File(entry.localPath),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: AppColors.cardElevated,
                alignment: Alignment.center,
                child: const Icon(Icons.broken_image_outlined),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$label · $dateStr$weightStr',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
