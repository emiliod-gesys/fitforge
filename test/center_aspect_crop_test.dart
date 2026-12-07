import 'dart:typed_data';
import 'dart:ui';

import 'package:fitforge/core/utils/center_aspect_crop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('centered 9:16 window trims both sides of a 3:4 portrait frame', () {
    final hole = centeredAspectRect(const Size(300, 400), workoutFinishPhotoAspectRatio);

    expect(hole.top, 0);
    expect(hole.height, 400);
    expect(hole.width, closeTo(225, 0.01));
    expect(hole.left, closeTo(37.5, 0.01));
  });

  test('a 9:16 frame is kept whole', () {
    final hole = centeredAspectRect(const Size(1080, 1920), workoutFinishPhotoAspectRatio);

    expect(hole, Offset.zero & const Size(1080, 1920));
  });

  test('jpeg crop keeps the center 9:16 band', () {
    final source = img.Image(width: 300, height: 400);
    final bytes = cropJpegToCenterAspect(Uint8List.fromList(img.encodeJpg(source)));
    final cropped = img.decodeImage(bytes)!;

    expect(cropped.width, 225);
    expect(cropped.height, 400);
  });

  test('front-camera mirror moves a left pixel to the right before cropping', () {
    final source = img.Image(width: 300, height: 400);
    for (var x = 56; x < 64; x++) {
      for (var y = 196; y < 204; y++) {
        source.setPixelRgb(x, y, 255, 0, 0);
      }
    }
    final bytes = cropJpegToCenterAspect(
      Uint8List.fromList(img.encodeJpg(source)),
      mirrorHorizontally: true,
    );
    final cropped = img.decodeImage(bytes)!;
    final cropLeft = centeredAspectRect(
      const Size(300, 400),
      workoutFinishPhotoAspectRatio,
    ).left.round();

    final moved = cropped.getPixel(299 - 60 - cropLeft, 200);
    final stayed = cropped.getPixel(60 - cropLeft, 200);
    expect(moved.r.toInt(), greaterThan(200));
    expect(stayed.r.toInt(), lessThan(40));
  });
}
