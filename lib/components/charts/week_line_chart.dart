import 'package:flutter/material.dart';
import 'package:onelook/components/charts/week_axis.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/utils/health_week.dart';

/// 7-day smooth line chart for Heart Rate (with dots) and Blood Pressure (dual).
class WeekLineChart extends StatelessWidget {
  final HealthWeek week;

  const WeekLineChart(this.week, {super.key});

  static const _chartHeight = 136.0;

  @override
  Widget build(BuildContext context) {
    final values = <double>[
      for (final d in week.days)
        if (d != null) ...[
          d.value,
          if (d.second != null) d.second!,
        ],
    ];
    final scale = WeekAxisScale.forMetric(week.metric, values);

    return Semantics(
      container: true,
      label: weekChartSemantics(week),
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                WeekYAxis(scale: scale, height: _chartHeight),
                const SizedBox(width: 4),
                Expanded(
                  child: SizedBox(
                    height: _chartHeight,
                    child: CustomPaint(
                      painter: _WeekLinePainter(week: week, scale: scale),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Row(
              children: [
                SizedBox(width: 32),
                Expanded(child: WeekDayAxis()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekLinePainter extends CustomPainter {
  final HealthWeek week;
  final WeekAxisScale scale;

  _WeekLinePainter({required this.week, required this.scale});

  static const _vPad = 8.0;

  @override
  void paint(Canvas canvas, Size size) {
    final isBp = week.metric == HealthMetric.bloodPressure;
    final primary = [for (final d in week.days) d?.value];

    if (isBp) {
      final secondary = [for (final d in week.days) d?.second];
      _paintSeries(canvas, size, primary, AppColors.violet, showDots: false);
      _paintSeries(canvas, size, secondary, AppColors.turquoise,
          showDots: false);
    } else {
      _paintSeries(canvas, size, primary, AppColors.violet, showDots: true);
    }
  }

  void _paintSeries(
    Canvas canvas,
    Size size,
    List<double?> values,
    Color lineColor, {
    required bool showDots,
  }) {
    final points = <Offset?>[
      for (int i = 0; i < 7; i++)
        values[i] == null ? null : _pointAt(size, i, values[i]!),
    ];

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Draw smooth segments between consecutive non-null days; skip gaps.
    var i = 0;
    while (i < 7) {
      if (points[i] == null) {
        i++;
        continue;
      }
      var end = i;
      while (end + 1 < 7 && points[end + 1] != null) {
        end++;
      }
      if (end > i) {
        final path = Path()..moveTo(points[i]!.dx, points[i]!.dy);
        for (var j = i; j < end; j++) {
          final p1 = points[j]!;
          final p2 = points[j + 1]!;
          final midX = (p1.dx + p2.dx) / 2;
          path.cubicTo(midX, p1.dy, midX, p2.dy, p2.dx, p2.dy);
        }
        canvas.drawPath(path, linePaint);
      } else if (!showDots) {
        // Isolated single day still renders as a dot.
        canvas.drawCircle(points[i]!, 5, Paint()..color = lineColor);
      }
      i = end + 1;
    }

    if (showDots) {
      for (var k = 0; k < 7; k++) {
        final pt = points[k];
        final val = values[k];
        if (pt == null || val == null) continue;
        final color = levelColor(week.metric, val, forDot: true);
        canvas.drawCircle(pt, 6, Paint()..color = color);
      }
    }
  }

  Offset _pointAt(Size size, int dayIndex, double value) {
    final colWidth = size.width / 7;
    final x = colWidth * dayIndex + colWidth / 2;
    final usableHeight = size.height - _vPad * 2;
    final y = size.height - _vPad - scale.fractionOf(value) * usableHeight;
    return Offset(x, y);
  }

  @override
  bool shouldRepaint(covariant _WeekLinePainter oldDelegate) =>
      oldDelegate.week != week;
}
