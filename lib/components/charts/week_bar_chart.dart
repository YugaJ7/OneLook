import 'package:flutter/material.dart';
import 'package:onelook/components/charts/week_axis.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/data/utils/health_week.dart';

/// 7-day vertical bar chart with rounded grey tracks and coloured fills.
class WeekBarChart extends StatelessWidget {
  final HealthWeek week;

  const WeekBarChart(this.week, {super.key});

  static const _chartHeight = 136.0;
  static const _barWidth = 22.0;

  @override
  Widget build(BuildContext context) {
    final values = week.days.map((d) => d?.value).whereType<double>().toList();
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
                    child: Row(
                      children: [
                        for (final day in week.days)
                          Expanded(
                              child: _BarColumn(
                                  week: week, day: day, scale: scale)),
                      ],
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

class _BarColumn extends StatelessWidget {
  final HealthWeek week;
  final DayValue? day;
  final WeekAxisScale scale;

  const _BarColumn({
    required this.week,
    required this.day,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    final value = day?.value;
    final fillHeight = value == null
        ? 0.0
        : (scale.fractionOf(value) * WeekBarChart._chartHeight)
            .clamp(12.0, WeekBarChart._chartHeight);

    return Center(
      child: Container(
        width: WeekBarChart._barWidth,
        height: WeekBarChart._chartHeight,
        decoration: BoxDecoration(
          color: AppColors.lilacPetalsDark,
          borderRadius: BorderRadius.circular(WeekBarChart._barWidth / 2),
        ),
        alignment: Alignment.bottomCenter,
        child: value == null
            ? null
            : Container(
                width: WeekBarChart._barWidth,
                height: fillHeight,
                decoration: BoxDecoration(
                  color: levelColor(week.metric, value),
                  borderRadius:
                      BorderRadius.circular(WeekBarChart._barWidth / 2),
                ),
              ),
      ),
    );
  }
}
