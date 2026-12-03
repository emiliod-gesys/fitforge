import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../fitforge_loading_indicator.dart';

/// Tarjeta de progreso inteligente durante operaciones de IA (Coach, Foto, Menú, Físico).
class FfAiThinkingStage extends StatefulWidget {
  final List<String> stages;
  final bool compact;

  const FfAiThinkingStage({
    super.key,
    required this.stages,
    this.compact = false,
  });

  @override
  State<FfAiThinkingStage> createState() => _FfAiThinkingStageState();
}

class _FfAiThinkingStageState extends State<FfAiThinkingStage> {
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.stages.length > 1) {
      _timer = Timer.periodic(const Duration(milliseconds: 2100), (_) {
        if (!mounted) return;
        setState(() {
          _index = (_index + 1) % widget.stages.length;
        });
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.accentColor;
    final label = widget.stages.isEmpty
        ? '...'
        : widget.stages[_index % widget.stages.length];

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppTokens.space16,
        vertical: widget.compact ? AppTokens.space12 : AppTokens.space16,
      ),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: widget.compact ? 30 : 38,
                height: widget.compact ? 30 : 38,
                child: FittedBox(
                  child: FitForgeLoadingIndicator(
                    size: widget.compact ? 22 : 28,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: child,
                  ),
                  child: Text(
                    label,
                    key: ValueKey(label),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Shimmer.fromColors(
              baseColor: accent.withValues(alpha: 0.18),
              highlightColor: accent,
              child: Container(
                height: 3.5,
                width: double.infinity,
                color: accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
