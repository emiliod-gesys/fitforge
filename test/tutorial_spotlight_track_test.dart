import 'package:fitforge/core/tutorials/tutorial_spotlight_track.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const beforeChip = Rect.fromLTWH(16, 280, 48, 48);
  const afterChip = Rect.fromLTWH(16, 340, 48, 48);

  test('espera a que el objetivo deje de moverse antes de mostrarlo', () {
    final track = TutorialSpotlightTrack();
    final start = DateTime(2026, 12, 7, 22, 30);

    expect(track.sample(beforeChip, start), isNull);
    expect(
      track.sample(afterChip, start.add(const Duration(milliseconds: 80))),
      isNull,
    );

    Rect? shown;
    for (var i = 0; i < TutorialSpotlightTrack.stableSamplesNeeded; i++) {
      shown = track.sample(
        afterChip,
        start.add(Duration(milliseconds: 160 + 80 * i)),
      );
    }

    expect(shown, afterChip);
  });

  test('un salto posterior mueve el recorte al sitio nuevo', () {
    final track = TutorialSpotlightTrack();
    final start = DateTime(2026, 12, 7, 22, 30);
    Rect? shown;
    for (var i = 0; i < TutorialSpotlightTrack.stableSamplesNeeded; i++) {
      shown = track.sample(
        beforeChip,
        start.add(Duration(milliseconds: 80 * i)),
      );
    }
    expect(shown, beforeChip);

    expect(
      track.sample(afterChip, start.add(const Duration(milliseconds: 400))),
      afterChip,
    );
  });

  test('al llegar al tope de espera usa la posición más reciente', () {
    final track = TutorialSpotlightTrack();
    final start = DateTime(2026, 12, 7, 22, 30);
    expect(track.sample(beforeChip, start), isNull);

    expect(
      track.sample(afterChip, start.add(TutorialSpotlightTrack.maxWait)),
      afterChip,
    );
  });

  test('un temblor de un píxel no cuenta como desplazamiento', () {
    final track = TutorialSpotlightTrack();
    final start = DateTime(2026, 12, 7, 22, 30);
    for (var i = 0; i < TutorialSpotlightTrack.stableSamplesNeeded; i++) {
      track.sample(beforeChip, start.add(Duration(milliseconds: 80 * i)));
    }

    final jitter = track.sample(
      beforeChip.shift(const Offset(0.4, 0.4)),
      start.add(const Duration(milliseconds: 400)),
    );

    expect(jitter, beforeChip);
  });
}
