import 'dart:math';

import 'package:flutter/material.dart';
import 'package:onelook/components/charts/week_axis.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/data/utils/health_week.dart';

/// 7-day vertical bar chart with rounded grey tracks and coloured fills.
class WeekBarChart extends StatelessWidget {
  final HealthWeek week;

  const WeekBarChart(this.week, {super.key});

  @override
  Widget build(BuildContext context) {
    final values = week.days.map((d) => d?.value).whereType<double>().toList();
    final scale = WeekAxisScale.forMetric(week.metric, values);
    return Semantics(
      container: true,
      label: weekChartSemantics(week),
      child: ExcludeSemantics(
        child: WeekPlot(
          scale: scale,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final day in week.days)
                _BarColumn(week: week, day: day, scale: scale),
            ],
          ),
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

  static const _minBarHeight = 12.0;
  static const _radius = BorderRadius.all(Radius.circular(weekColumnWidth / 2));

  @override
  Widget build(BuildContext context) {
    final value = day?.value;
    return Container(
      width: weekColumnWidth,
      height: weekPlotHeight,
      alignment: Alignment.bottomCenter,
      decoration: const BoxDecoration(
          color: AppColors.lilacPetalsDark, borderRadius: _radius),
      child: value == null
          ? null
          : Container(
              // Low values stay visible.
              height:
                  max(_minBarHeight, scale.fractionOf(value) * weekPlotHeight),
              decoration: BoxDecoration(
                  color: levelColor(week.metric, value), borderRadius: _radius),
            ),
    );
  }
}
