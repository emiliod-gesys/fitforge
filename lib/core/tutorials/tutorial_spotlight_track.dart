import 'package:flutter/material.dart';

/// Decide cuándo pintar el recorte del tutorial.
///
/// En el entreno el historial, la sugerencia de carga y los controles de la
/// máquina aparecen después del primer frame y empujan el círculo de la serie.
/// Medir una sola vez deja el foco en el sitio viejo.
class TutorialSpotlightTrack {
  static const stableSamplesNeeded = 4;
  static const maxWait = Duration(milliseconds: 1400);
  static const slop = 1.0;

  Rect? shown;
  Rect? _pending;
  int _stable = 0;
  DateTime? _firstSeen;

  void reset() {
    shown = null;
    _pending = null;
    _stable = 0;
    _firstSeen = null;
  }

  /// El recorte a pintar, o null mientras el objetivo sigue desplazándose.
  Rect? sample(Rect next, DateTime now) {
    _firstSeen ??= now;
    final anchor = shown ?? _pending;
    if (anchor != null && near(anchor, next)) {
      _stable++;
    } else {
      // Esta lectura es la primera de una racha quieta.
      _stable = 1;
      _pending = next;
    }

    final waited = now.difference(_firstSeen!) >= maxWait;
    if (shown == null) {
      if (_stable < stableSamplesNeeded && !waited) return null;
      shown = next;
      return next;
    }
    if (near(shown!, next)) return shown;
    shown = next;
    return next;
  }

  static bool near(Rect a, Rect b) {
    return (a.left - b.left).abs() <= slop &&
        (a.top - b.top).abs() <= slop &&
        (a.width - b.width).abs() <= slop &&
        (a.height - b.height).abs() <= slop;
  }
}
