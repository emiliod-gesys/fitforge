import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/muscle_rank_calculator.dart';
import '../../core/utils/player_level.dart';
import '../../core/utils/player_level_badge.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n_extensions.dart';
import '../../models/profile.dart';
import '../body_mannequin/body_mannequin.dart';

enum _SymmetryTab { ranks, weeklySets }

class ProgressSymmetryRanksCard extends StatefulWidget {
  final SymmetrySummary summary;
  final Gender? gender;

  const ProgressSymmetryRanksCard({
    super.key,
    required this.summary,
    this.gender,
  });

  @override
  State<ProgressSymmetryRanksCard> createState() =>
      _ProgressSymmetryRanksCardState();
}

class _ProgressSymmetryRanksCardState extends State<ProgressSymmetryRanksCard> {
  _SymmetryTab _tab = _SymmetryTab.ranks;
  String? _selectedMuscle;

  static const _rankPalette = <Color>[
    Color(0xFFC47D4E), // Bronce
    Color(0xFFB8C4D0), // Plata
    Color(0xFFE6C35C), // Oro
    Color(0xFF3DCF8E), // Esmeralda
    Color(0xFF4A9EFF), // Diamante / Simétrico
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final isEn = lang == 'en';
    final accent = context.accentColor;

    final intensities = <String, double>{
      for (final entry in widget.summary.byMuscle.entries)
        entry.key: entry.value.league.heatmapIntensity,
    };
    final selectedScore = _selectedMuscle != null
        ? widget.summary.byMuscle[_selectedMuscle!]
        : null;
    final hint = widget.summary.imbalanceHint(lang);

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
                      isEn ? 'Muscle Ranks & Symmetry' : 'Rangos musculares y simetría',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isEn
                          ? 'Relative to your bodyweight (${l10n.milestoneTierBronze} → ${l10n.playerLevelTierImmortal})'
                          : 'Ajustado a tu peso corporal (${l10n.milestoneTierBronze} → ${l10n.playerLevelTierImmortal})',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: widget.summary.overall.league.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: widget.summary.overall.league.color.withValues(alpha: 0.6),
                  ),
                ),
                child: Text(
                  _forgenRankLabel(l10n, widget.summary.overall.league, lang),
                  style: TextStyle(
                    color: widget.summary.overall.league.color,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.cardElevated,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _TabPill(
                    label: isEn ? 'Body Ranks' : 'Mapa de rangos',
                    selected: _tab == _SymmetryTab.ranks,
                    accent: accent,
                    onTap: () => setState(() => _tab = _SymmetryTab.ranks),
                  ),
                ),
                Expanded(
                  child: _TabPill(
                    label: isEn ? 'Weekly Sets (10–20)' : 'Series / sem (10–20)',
                    selected: _tab == _SymmetryTab.weeklySets,
                    accent: accent,
                    onTap: () => setState(() => _tab = _SymmetryTab.weeklySets),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_tab == _SymmetryTab.ranks) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 142,
                  child: Column(
                    children: [
                      SizedBox(
                        height: 228,
                        child: BodyMannequin(
                          directIntensities: intensities,
                          paletteColors: _rankPalette,
                          gender: widget.gender,
                          focusGroup: _selectedMuscle,
                          compact: true,
                        ),
                      ),
                      _RankGuideButton(
                        label: isEn ? 'Ranks' : 'Rangos',
                        onTap: () => _openRankGuide(context, l10n, isEn),
                      ),
                      if (selectedScore != null)
                        _SelectedRankBadge(
                          assetPath: PlayerLevelBadge.assetForTierIndex(
                            selectedScore.league.tierIndex,
                          ),
                          label: _forgenRankLabel(l10n, selectedScore.league, lang),
                          color: selectedScore.league.color,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.summary.symmetryPercent > 0) ...[
                        Row(
                          children: [
                            Text(
                              isEn ? 'Symmetry' : 'Simetría',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${widget.summary.symmetryPercent}%',
                              style: TextStyle(
                                color: accent,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: widget.summary.symmetryPercent / 100.0,
                            minHeight: 5,
                            backgroundColor: AppColors.border,
                            color: accent,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final m in MuscleRankCalculator.rankedMuscles)
                            _MuscleRankChip(
                              label: l10n.muscleLabel(m),
                              rankLabel: _forgenRankLabel(
                                l10n,
                                widget.summary.byMuscle[m]!.league,
                                lang,
                              ),
                              score: widget.summary.byMuscle[m]!,
                              selected: _selectedMuscle == m,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() {
                                  _selectedMuscle =
                                      _selectedMuscle == m ? null : m;
                                });
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (selectedScore != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.cardElevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selectedScore.league.color.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${l10n.muscleLabel(selectedScore.muscle)} · ${_forgenRankLabel(l10n, selectedScore.league, lang)}',
                            style: TextStyle(
                              color: selectedScore.league.color,
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            selectedScore.bestRatioToBodyweight != null
                                ? (isEn
                                    ? 'Best lift: ${selectedScore.topExerciseName ?? '-'} (${selectedScore.bestRatioToBodyweight!.toStringAsFixed(2)}× BW)'
                                        '${selectedScore.bestLiftAdjusted ? '\nComparable load, after the machine angle or pulley.' : ''}'
                                    : 'Mejor marca: ${selectedScore.topExerciseName ?? '-'} (${selectedScore.bestRatioToBodyweight!.toStringAsFixed(2)}× tu peso)'
                                        '${selectedScore.bestLiftAdjusted ? '\nCarga comparable, ya descontada la mecánica de la máquina o la polea.' : ''}')
                                : (isEn
                                    ? 'Complete a free-weight exercise for this muscle to unlock rank.'
                                    : 'Completa un ejercicio con peso libre de este grupo para desbloquear su rango.'),
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (hint != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accent.withValues(alpha: 0.32)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.balance_rounded, size: 18, color: accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hint,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12.5,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ] else ...[
            Text(
              isEn
                  ? 'Effective sets logged in the last 7 days (hypertrophy sweet spot: 10–20 sets).'
                  : 'Series efectivas en los últimos 7 días (zona óptima de hipertrofia: 10–20 series).',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 12),
            for (final m in MuscleRankCalculator.rankedMuscles) ...[
              _WeeklySetBar(
                label: l10n.muscleLabel(m),
                sets: widget.summary.byMuscle[m]?.weeklyEffectiveSets ?? 0,
                accent: accent,
              ),
              const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }

  void _openRankGuide(BuildContext context, AppLocalizations l10n, bool isEn) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.card,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.72,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              children: [
                Text(
                  isEn ? 'Forgen ranks' : 'Rangos de Forgen',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  isEn
                      ? 'The same badges as your level and milestones.'
                      : 'Los mismos emblemas del nivel y de los hitos.',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                ),
                const SizedBox(height: 12),
                for (var tier = 1; tier <= PlayerLevelBadge.tierCount; tier++)
                  _RankGuideRow(
                    tier: PlayerLevelBadge.describeTier(tier)!,
                    name: l10n.forgenTierName(tier),
                    isEn: isEn,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RankGuideButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _RankGuideButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      style: TextButton.styleFrom(
        foregroundColor: AppColors.textMuted,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        minimumSize: const Size(0, 28),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.military_tech_outlined, size: 14),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _SelectedRankBadge extends StatelessWidget {
  final String? assetPath;
  final String label;
  final Color color;

  const _SelectedRankBadge({
    required this.assetPath,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 86,
          child: assetPath != null
              ? Image.asset(assetPath!, fit: BoxFit.contain)
              : Icon(Icons.shield_outlined, size: 52, color: color),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _RankGuideRow extends StatelessWidget {
  final ({int minLevel, int maxLevel, String assetPath}) tier;
  final String name;
  final bool isEn;

  const _RankGuideRow({
    required this.tier,
    required this.name,
    required this.isEn,
  });

  @override
  Widget build(BuildContext context) {
    final top = tier.maxLevel >= PlayerLevelCalculator.maxLevel;
    final range = top
        ? (isEn ? 'Level ${tier.minLevel}+' : 'Nivel ${tier.minLevel}+')
        : (isEn
            ? 'Levels ${tier.minLevel}–${tier.maxLevel}'
            : 'Niveles ${tier.minLevel}–${tier.maxLevel}');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Image.asset(tier.assetPath, width: 42, height: 42, fit: BoxFit.contain),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                Text(range, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _TabPill({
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
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            color: selected ? AppColors.textPrimary : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

String _forgenRankLabel(AppLocalizations l10n, MuscleLeague league, String lang) {
  if (league == MuscleLeague.unranked) {
    return lang == 'en' ? 'Unranked' : 'Sin rango';
  }
  return l10n.forgenTierName(league.tierIndex);
}

class _MuscleRankChip extends StatelessWidget {
  final String label;
  final String rankLabel;
  final MuscleRankScore score;
  final bool selected;
  final VoidCallback onTap;

  const _MuscleRankChip({
    required this.label,
    required this.rankLabel,
    required this.score,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = score.league.color;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? c.withValues(alpha: 0.22) : AppColors.cardElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? c : c.withValues(alpha: 0.38),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            Text(
              '$label · $rankLabel',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklySetBar extends StatelessWidget {
  final String label;
  final int sets;
  final Color accent;

  const _WeeklySetBar({
    required this.label,
    required this.sets,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = (sets / 20.0).clamp(0.0, 1.0);
    final barColor = sets >= 10 && sets <= 20
        ? AppColors.success
        : sets > 20
            ? AppColors.warning
            : accent;

    return Row(
      children: [
        SizedBox(
          width: 108,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 7,
              backgroundColor: AppColors.cardElevated,
              color: barColor,
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 44,
          child: Text(
            '$sets',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
              color: barColor,
            ),
          ),
        ),
      ],
    );
  }
}
