import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme/app_accent.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_tokens.dart';

enum VoiceButtonMode { idle, listening, working }

/// Botón del asistente de voz. Se arrastra, se pega al borde más cercano y
/// recuerda dónde lo dejaron. Debe ser hijo directo de un [Stack].
class VoiceFloatingButton extends StatefulWidget {
  const VoiceFloatingButton({
    super.key,
    required this.mode,
    required this.onTap,
    required this.label,
  });

  final VoiceButtonMode mode;
  final VoidCallback onTap;
  final String label;

  static const size = 52.0;
  static const _edge = 12.0;
  static const _prefsRight = 'voice_button_right';
  static const _prefsY = 'voice_button_y';

  @override
  State<VoiceFloatingButton> createState() => _VoiceFloatingButtonState();
}

class _VoiceFloatingButtonState extends State<VoiceFloatingButton> {
  bool _right = true;
  double? _y;
  Offset? _drag;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final right = prefs.getBool(VoiceFloatingButton._prefsRight);
    final y = prefs.getDouble(VoiceFloatingButton._prefsY);
    if (!mounted) return;
    setState(() {
      _right = right ?? true;
      _y = y?.clamp(0.0, 1.0);
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(VoiceFloatingButton._prefsRight, _right);
    final y = _y;
    if (y != null) await prefs.setDouble(VoiceFloatingButton._prefsY, y);
  }

  @override
  Widget build(BuildContext context) {
    const size = VoiceFloatingButton.size;
    const edge = VoiceFloatingButton._edge;
    final media = MediaQuery.of(context);
    const minX = edge;
    final maxX = (media.size.width - size - edge).clamp(minX, double.infinity);
    final minY = media.padding.top + edge;
    final maxY = (media.size.height - media.padding.bottom - size - edge)
        .clamp(minY, double.infinity);
    final restY = _y == null
        ? (maxY - AppTokens.navBarHeight - 64).clamp(minY, maxY)
        : minY + _y! * (maxY - minY);
    final pos = _drag ?? Offset(_right ? maxX : minX, restY);

    Offset clamp(Offset value) => Offset(
          value.dx.clamp(minX, maxX),
          value.dy.clamp(minY, maxY),
        );

    return AnimatedPositioned(
      duration: _drag == null ? const Duration(milliseconds: 280) : Duration.zero,
      curve: Curves.easeOutCubic,
      left: pos.dx,
      top: pos.dy,
      child: Semantics(
        button: true,
        label: widget.label,
        child: GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            widget.onTap();
          },
          onPanStart: (_) => setState(() => _drag = pos),
          onPanUpdate: (details) {
            final current = _drag ?? pos;
            setState(() => _drag = clamp(current + details.delta));
          },
          onPanEnd: (_) {
            final dropped = _drag ?? pos;
            setState(() {
              _right = dropped.dx + size / 2 > media.size.width / 2;
              _y = maxY > minY ? (dropped.dy - minY) / (maxY - minY) : 0;
              _drag = null;
            });
            _save();
          },
          onPanCancel: () => setState(() => _drag = null),
          child: _VoiceOrb(mode: widget.mode, lifted: _drag != null),
        ),
      ),
    );
  }
}

class _VoiceOrb extends StatelessWidget {
  const _VoiceOrb({required this.mode, required this.lifted});

  final VoiceButtonMode mode;
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final accent = context.accentColor;
    final active = mode != VoiceButtonMode.idle;
    const size = VoiceFloatingButton.size;

    final Widget face = active
        ? Stack(
            key: ValueKey(mode),
            alignment: Alignment.center,
            children: [
              const SizedBox(
                width: size - 14,
                height: size - 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2.6,
                  strokeCap: StrokeCap.round,
                  color: Colors.black,
                ),
              ),
              if (mode == VoiceButtonMode.listening)
                const Icon(Icons.stop_rounded, color: Colors.black, size: 18),
            ],
          )
        : Icon(
            Icons.mic_rounded,
            key: const ValueKey(VoiceButtonMode.idle),
            color: accent,
            size: 24,
          );

    return AnimatedScale(
      scale: lifted ? 1.1 : 1,
      duration: const Duration(milliseconds: 160),
      child: AnimatedOpacity(
        opacity: active || lifted ? 1 : 0.88,
        duration: const Duration(milliseconds: 200),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? accent : AppColors.cardElevated,
            border: Border.all(
              color: active ? accent : accent.withValues(alpha: 0.5),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: active
                    ? accent.withValues(alpha: 0.45)
                    : Colors.black.withValues(alpha: 0.45),
                blurRadius: active ? 18 : 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: face,
          ),
        ),
      ),
    );
  }
}
