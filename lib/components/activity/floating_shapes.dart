import 'dart:math';

import 'package:flutter/material.dart';
import 'package:onelook/constants/app_color.dart';

/// The pastel shapes behind a running activity, laid out on a 360 x 800 canvas
/// and stretched to the screen.
class FloatingShapes extends StatelessWidget {
  final bool isBreathing;

  const FloatingShapes({super.key, this.isBreathing = false});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          size: Size.infinite,
          painter: _ShapesPainter(isBreathing: isBreathing),
        ),
      );
}

class _ShapesPainter extends CustomPainter {
  final bool isBreathing;

  const _ShapesPainter({required this.isBreathing});

  static const _design = Size(360, 800);
  static final _violet = AppColors.violetLight.withAlpha(153);
  static final _teal = AppColors.waterLight.withAlpha(204);
  static final _yellow = AppColors.sunnyYellowLight.withAlpha(153);
  static const _pink = AppColors.peachLight;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final scaleX = size.width / _design.width;
    final scaleY = size.height / _design.height;
    final radiusScale = min(scaleX, scaleY);
    Offset at(double x, double y) => Offset(x * scaleX, y * scaleY);

    void ring(Offset center, double radius, double width, double start,
        double sweep) {
      canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius * radiusScale),
          _radians(start),
          _radians(sweep),
          false,
          Paint()
            ..color = _violet
            ..style = PaintingStyle.stroke
            ..strokeWidth = width * radiusScale);
    }

    void half(
        Offset center, double radius, double start, double sweep, Color color) {
      canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius * radiusScale),
          _radians(start),
          _radians(sweep),
          false,
          Paint()..color = color);
    }

    if (isBreathing) {
      ring(at(297, -33), 145, 64, 0, 360);
      half(at(-46, 324), 171, -61, 180, _teal);
      half(at(276, 462), 36, -151, 180, _yellow);
      half(at(358, 738), 45, 0, 360, _pink);
      return;
    }
    ring(at(-16, 140), 96, 44, -180, 241);
    half(at(283, 167), 39, -46, 180, _yellow);
    half(at(19, 547), 81, 0, 360, _pink);
    half(at(305, 662), 114, -139, -180, _teal);
  }

  static double _radians(double degrees) => degrees * pi / 180;

  @override
  bool shouldRepaint(_ShapesPainter oldDelegate) =>
      oldDelegate.isBreathing != isBreathing;
}
