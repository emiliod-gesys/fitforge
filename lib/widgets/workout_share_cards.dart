import 'dart:io';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/cardio_format.dart';
import '../core/utils/quantity_format.dart';
import '../core/utils/unit_converter.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_extensions.dart';
import '../models/workout.dart';
import '../models/workout_summary.dart';
import '../services/feed_media_service.dart';
import 'fitforge_logo.dart';
import 'route_silhouette.dart';
import 'runner_surface_picker.dart';

/// Lienzo lógico 9:16. Con [workoutShareStoryPixelRatio] la captura es 1080×1920.
const workoutShareStoryWidth = 360.0;
const workoutShareStoryHeight = 640.0;
const workoutShareStoryPixelRatio = 3.0;

class WorkoutShareCard extends StatelessWidget {
  final WorkoutSummaryData summary;
  final String unitSystem;
  final AppLocalizations l10n;

  const WorkoutShareCard({
    super.key,
    required this.summary,
    required this.unitSystem,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: workoutShareStoryWidth / workoutShareStoryHeight,
      child: FittedBox(
        fit: BoxFit.contain,
        child: WorkoutShareStory(summary: summary, unitSystem: unitSystem, l10n: l10n),
      ),
    );
  }
}

/// Lienzo fijo 360×640. La vista lo escala; la captura usa este tamaño.
class WorkoutShareStory extends StatelessWidget {
  final WorkoutSummaryData summary;
  final String unitSystem;
  final AppLocalizations l10n;

  const WorkoutShareStory({
    super.key,
    required this.summary,
    required this.unitSystem,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: SizedBox(
        width: workoutShareStoryWidth,
        height: workoutShareStoryHeight,
        child: _StoryCanvas(summary: summary, unitSystem: unitSystem, l10n: l10n),
      ),
    );
  }
}

const _textShadows = [
  Shadow(color: Color(0x99000000), blurRadius: 10),
];

class _StoryCanvas extends StatelessWidget {
  final WorkoutSummaryData summary;
  final String unitSystem;
  final AppLocalizations l10n;

  const _StoryCanvas({
    required this.summary,
    required this.unitSystem,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final when = (summary.workout.completedAt ?? summary.workout.startedAt).toLocal();
    final dateLabel = DateFormat('d MMM', l10n.localeName).format(when);
    final mode = _modeLabel(summary, l10n);
    final overline = [dateLabel, if (mode != null) mode].join(' · ').toUpperCase();
    final stats = _storyStats(summary, unitSystem, l10n);
    final highlight = _storyHighlight(summary, unitSystem, l10n);
    final subtitle = _subtitle(summary, l10n);
    final hasPhoto = summary.hasFinishPhoto;
    final route = summary.workout.runnerRoute;
    final showRoute = route.length >= 2;

    return ClipRect(
      child: ColoredBox(
        color: AppColors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasPhoto)
              _StoryFinishPhoto(summary: summary)
            else ...[
              const _StoryScrim(),
              Align(
                alignment: const Alignment(0, -0.35),
                child: showRoute
                    ? SizedBox(
                        width: 240,
                        height: 240,
                        child: RouteSilhouette.fromRoute(route, strokeWidth: 5),
                      )
                    : Opacity(
                        opacity: 0.07,
                        child: Image.asset(
                          ForgenBrandAssets.iconWhite,
                          height: 220,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
              ),
            ],
            const _StoryShade(),
            if (hasPhoto && showRoute)
              Positioned(
                top: 64,
                right: 20,
                width: 96,
                height: 96,
                child: RouteSilhouette.fromRoute(route, strokeWidth: 3),
              ),
            // Leaves room for the reply bar Instagram draws over the bottom of a story.
            Positioned(
              left: 22,
              right: 22,
              bottom: 76,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    overline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xD9FFFFFF),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      shadows: _textShadows,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        _activityIcon(summary),
                        color: Colors.white,
                        size: 22,
                        shadows: _textShadows,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.workoutDisplayName(summary.workout.name),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                            shadows: _textShadows,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const _BrandLockup(),
                    ],
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.only(left: 30),
                      child: Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xD9FFFFFF),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          shadows: _textShadows,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  _StoryStatsRow(stats: stats),
                  if (highlight != null) ...[
                    const SizedBox(height: 14),
                    _HighlightPill(highlight: highlight),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandLockup extends StatelessWidget {
  const _BrandLockup();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          ForgenBrandAssets.iconWhite,
          height: 18,
          filterQuality: FilterQuality.high,
        ),
        const SizedBox(width: 6),
        const Text(
          'FORGEN',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.6,
            shadows: _textShadows,
          ),
        ),
      ],
    );
  }
}

class _StoryStatsRow extends StatelessWidget {
  final List<_StoryStat> stats;

  const _StoryStatsRow({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < stats.length; i++) ...[
          if (i > 0) const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stats[i].label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xD9FFFFFF),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    shadows: _textShadows,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    stats[i].value,
                    maxLines: 1,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                      shadows: _textShadows,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _HighlightPill extends StatelessWidget {
  final _StoryHighlight highlight;

  const _HighlightPill({required this.highlight});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0x59000000),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: highlight.color.withValues(alpha: 0.8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(highlight.icon, size: 14, color: highlight.color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              highlight.text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Oscurece arriba y, sobre todo, abajo para que el texto se lea sobre cualquier foto.
class _StoryShade extends StatelessWidget {
  const _StoryShade();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x66000000),
            Color(0x00000000),
            Color(0x00000000),
            Color(0x8C000000),
            Color(0xD9000000),
          ],
          stops: [0, 0.2, 0.42, 0.7, 1],
        ),
      ),
    );
  }
}

class _StoryScrim extends StatelessWidget {
  const _StoryScrim();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.35),
          radius: 0.95,
          colors: [Color(0x474A9EFF), Color(0x00000000)],
        ),
      ),
    );
  }
}

class _StoryFinishPhoto extends StatefulWidget {
  final WorkoutSummaryData summary;

  const _StoryFinishPhoto({required this.summary});

  @override
  State<_StoryFinishPhoto> createState() => _StoryFinishPhotoState();
}

class _StoryFinishPhotoState extends State<_StoryFinishPhoto> {
  String? _url;

  @override
  void initState() {
    super.initState();
    final local = widget.summary.finishPhotoLocalPath;
    if (local != null && local.isNotEmpty) return;
    final storage = widget.summary.finishPhotoStoragePath;
    if (storage == null || storage.isEmpty) return;
    FeedMediaService().signedUrlForPath(storage).then((url) {
      if (mounted) setState(() => _url = url);
    });
  }

  @override
  Widget build(BuildContext context) {
    final local = widget.summary.finishPhotoLocalPath;
    if (local != null && local.isNotEmpty) {
      return Image.file(
        File(local),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    }
    if (_url != null) {
      return CachedNetworkImage(
        imageUrl: _url!,
        fit: BoxFit.cover,
        placeholder: (_, __) => const SizedBox.shrink(),
        errorWidget: (_, __, ___) => const SizedBox.shrink(),
      );
    }
    return const SizedBox.shrink();
  }
}

class _StoryStat {
  final String label;
  final String value;

  const _StoryStat(this.label, this.value);
}

class _StoryHighlight {
  final String text;
  final Color color;
  final IconData icon;

  const _StoryHighlight(this.text, this.color, this.icon);
}

IconData _activityIcon(WorkoutSummaryData summary) {
  if (summary.hasHyroxSplits) return Icons.bolt_rounded;
  if (summary.isRunner) return Icons.directions_run_rounded;
  return Icons.fitness_center_rounded;
}

String? _modeLabel(WorkoutSummaryData summary, AppLocalizations l10n) {
  if (summary.hasHyroxSplits) return l10n.hyroxSystemBadge;
  if (summary.isRunner) return l10n.runnerSystemBadge;
  return null;
}

String? _subtitle(WorkoutSummaryData summary, AppLocalizations l10n) {
  if (summary.isRunner && !summary.hasHyroxSplits) {
    final surface = summary.workout.runnerSurface;
    if (surface != null) return runnerSurfaceLabel(l10n, surface);
    return null;
  }
  final count = summary.exercises.length;
  if (count <= 0) return null;
  return l10n.shareStoryExerciseCount(count);
}

WorkoutSet? _cardioSet(WorkoutSummaryData summary) {
  for (final ex in summary.workout.exercises) {
    for (final set in ex.sets) {
      if (set.completed && set.isCardio) return set;
    }
  }
  return null;
}

/// "1 h 4 min" para pesas; con [precise], reloj con segundos para correr o Hyrox.
String _storyDuration(int seconds, {bool precise = false}) {
  if (seconds <= 0) return '—';
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  if (precise) {
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    return h > 0 ? '$h:$mm:$ss' : '$m:$ss';
  }
  if (h > 0) return m > 0 ? '$h h $m min' : '$h h';
  return '${math.max(m, 1)} min';
}

int _storySeconds(WorkoutSummaryData summary, {int? seconds}) {
  final value = seconds ?? _cardioSet(summary)?.durationSeconds;
  if (value != null && value > 0) return value;
  return summary.durationMinutes * 60;
}

List<_StoryStat> _storyStats(
  WorkoutSummaryData summary,
  String unitSystem,
  AppLocalizations l10n,
) {
  final calories = summary.hasCalorieEstimate
      ? _StoryStat(
          l10n.caloriesBurned,
          QuantityFormat.kcal(summary.calorieEstimate.caloriesKcal!),
        )
      : null;

  if (summary.hasHyroxSplits) {
    return [
      _StoryStat(
        l10n.runnerTime,
        _storyDuration(
          _storySeconds(summary, seconds: summary.hyroxTotalSeconds),
          precise: true,
        ),
      ),
      _StoryStat(l10n.shareStoryStations, '${summary.hyroxSplits.length}'),
      if (calories != null) calories,
    ];
  }

  if (summary.isRunner) {
    final cardio = _cardioSet(summary);
    return [
      _StoryStat(
        l10n.runnerDistance,
        CardioFormat.distance(cardio?.distanceMeters, unitSystem),
      ),
      _StoryStat(
        l10n.runnerAvgPace,
        CardioFormat.pace(summary.workout.runnerAvgPaceSecPerKm, unitSystem),
      ),
      _StoryStat(l10n.runnerTime, _storyDuration(_storySeconds(summary), precise: true)),
    ];
  }

  final maxWeight = summary.maxWeightKg;
  final third = calories ??
      (maxWeight != null && maxWeight > 0
          ? _StoryStat(l10n.maxWeight, UnitConverter.formatGymMass(maxWeight, unitSystem))
          : _StoryStat(l10n.reps, QuantityFormat.integer(summary.totalReps)));

  return [
    _StoryStat(l10n.runnerTime, _storyDuration(summary.durationMinutes * 60)),
    _StoryStat(l10n.volume, UnitConverter.formatVolume(summary.totalVolumeKg, unitSystem)),
    third,
  ];
}

_StoryHighlight? _storyHighlight(
  WorkoutSummaryData summary,
  String unitSystem,
  AppLocalizations l10n,
) {
  final gym = !summary.isRunner && !summary.hasHyroxSplits;

  if (gym) {
    final percent = summary.volumeImprovementPercent;
    if (percent != null && percent >= 1) {
      return _StoryHighlight(
        l10n.summaryVolumeUp(percent.toStringAsFixed(0)),
        AppColors.cobalt,
        Icons.trending_up_rounded,
      );
    }
  }

  if (summary.hasNewPersonalRecords) {
    return _StoryHighlight(
      l10n.shareStoryNewRecords(summary.newPersonalRecords.length),
      AppColors.prHighlight,
      Icons.emoji_events_rounded,
    );
  }

  if (summary.isRunner && !summary.hasHyroxSplits) {
    final gain = summary.workout.runnerElevationGainMeters;
    final outdoor = summary.workout.runnerRoute.length >= 2;
    if (outdoor && gain != null && gain > 0) {
      return _StoryHighlight(
        '${l10n.runnerElevationGain} · ${CardioFormat.elevation(gain, unitSystem)}',
        AppColors.cobalt,
        Icons.terrain_rounded,
      );
    }
  }

  return null;
}
