import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/runner/runner_models.dart';

/// Trazo del recorrido sin mapa, como silueta blanca.
class RouteSilhouette extends StatelessWidget {
  /// Puntos con x hacia la derecha e y hacia abajo, en cualquier escala.
  final List<Offset> shape;
  final double strokeWidth;
  final Color color;

  const RouteSilhouette({
    super.key,
    required this.shape,
    required this.strokeWidth,
    this.color = Colors.white,
  });

  RouteSilhouette.fromRoute(
    List<RunnerRoutePoint> points, {
    super.key,
    required this.strokeWidth,
    this.color = Colors.white,
  }) : shape = projectRoute(points);

  /// Proyección equirectangular con el norte arriba.
  static List<Offset> projectRoute(List<RunnerRoutePoint> points) {
    if (points.length < 2) return const [];
    final meanLat = points.fold<double>(0, (sum, p) => sum + p.lat) / points.length;
    final lngScale = math.cos(meanLat * math.pi / 180);
    return [for (final p in points) Offset(p.lng * lngScale, -p.lat)];
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _RouteSilhouettePainter(
        shape: shape,
        strokeWidth: strokeWidth,
        color: color,
      ),
    );
  }
}

class _RouteSilhouettePainter extends CustomPainter {
  final List<Offset> shape;
  final double strokeWidth;
  final Color color;

  const _RouteSilhouettePainter({
    required this.shape,
    required this.strokeWidth,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (shape.length < 2) return;
    final xs = [for (final p in shape) p.dx];
    final ys = [for (final p in shape) p.dy];
    final minX = xs.reduce(math.min);
    final maxX = xs.reduce(math.max);
    final minY = ys.reduce(math.min);
    final maxY = ys.reduce(math.max);
    final spanX = maxX - minX;
    final spanY = maxY - minY;
    if (spanX <= 0 && spanY <= 0) return;

    final inset = strokeWidth * 1.5;
    final width = size.width - inset * 2;
    final height = size.height - inset * 2;
    final scale = math.min(
      spanX > 0 ? width / spanX : double.infinity,
      spanY > 0 ? height / spanY : double.infinity,
    );
    final dx = inset + (width - spanX * scale) / 2;
    final dy = inset + (height - spanY * scale) / 2;

    final path = Path()..moveTo(dx + (xs[0] - minX) * scale, dy + (ys[0] - minY) * scale);
    for (var i = 1; i < xs.length; i++) {
      path.lineTo(dx + (xs[i] - minX) * scale, dy + (ys[i] - minY) * scale);
    }

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = strokeWidth + 2
        ..color = const Color(0x59000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = strokeWidth
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _RouteSilhouettePainter oldDelegate) =>
      !listEquals(oldDelegate.shape, shape) ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.color != color;
}
