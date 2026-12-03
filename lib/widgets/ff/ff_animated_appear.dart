import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Entrada escalonada fluida y sobria para superficies y tarjetas de FORGEN.
class FfAnimatedAppear extends StatelessWidget {
  final Widget child;
  final int index;
  final Duration duration;

  const FfAnimatedAppear({
    super.key,
    required this.child,
    this.index = 0,
    this.duration = const Duration(milliseconds: 240),
  });

  @override
  Widget build(BuildContext context) {
    final delayMs = (index.clamp(0, 8) * 42);
    return child
        .animate()
        .fadeIn(
          delay: Duration(milliseconds: delayMs),
          duration: duration,
          curve: Curves.easeOutCubic,
        )
        .slideY(
          begin: 0.024,
          end: 0,
          delay: Duration(milliseconds: delayMs),
          duration: duration,
          curve: Curves.easeOutCubic,
        );
  }
}

/// Contador interpolado para cambios de calorías, gramos, XP o volumen.
class FfAnimatedInt extends StatelessWidget {
  final int value;
  final TextStyle? style;
  final String prefix;
  final String suffix;
  final Duration duration;

  const FfAnimatedInt({
    super.key,
    required this.value,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.duration = const Duration(milliseconds: 420),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, animated, _) {
        return Text(
          '$prefix${animated.round()}$suffix',
          style: style,
        );
      },
    );
  }
}
