import 'dart:math';

import 'package:flutter/material.dart';
import 'package:onelook/components/charts/week_axis.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/data/models/daily_total.dart';
import 'package:onelook/data/utils/number_label.dart';
import 'package:onelook/data/utils/progress.dart';
import 'package:onelook/data/utils/total_week.dart';

/// 7-day vertical bar chart for a [TotalWeek], with violet fills.
class TotalBarChart extends StatelessWidget {
  final TotalWeek week;

  const TotalBarChart(this.week, {super.key});

  @override
  Widget build(BuildContext context) {
    final scale = _scaleFor(week);
    return Semantics(
      container: true,
      label: _semanticsLabel(week),
      child: ExcludeSemantics(
        child: WeekPlot(
          scale: scale,
          formatTick: (v) => _formatTick(week.kind, v),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final day in week.days)
                _TotalBarColumn(value: day, scale: scale),
            ],
          ),
        ),
      ),
    );
  }

  static WeekAxisScale _scaleFor(TotalWeek week) {
    final highest = week.days.whereType<double>().fold<double>(0, max);
    final isSleep = week.kind == HealthTotal.sleep;
    final rawMax = isSleep ? highest / 60 : highest;
    if (rawMax <= 0) {
      return const WeekAxisScale(min: 0, max: 1, ticks: [0, 1]);
    }
    final target = rawMax * 1.05;
    final roughStep = target / 3;
    final magnitude = pow(10, (log(roughStep) / ln10).floor()).toDouble();
    final residual = roughStep / magnitude;
    final nice = switch (residual) {
      <= 1 => 1.0,
      <= 2 => 2.0,
      <= 5 => 5.0,
      _ => 10.0,
    };
    final step = nice * magnitude;
    final count = (target / step).ceil().clamp(2, 5);
    final factor = isSleep ? 60.0 : 1.0;
    return WeekAxisScale(
      min: 0,
      max: step * count * factor,
      ticks: [for (int i = 0; i <= count; i++) i * step * factor],
    );
  }

  static String _formatTick(HealthTotal kind, double value) {
    if (kind == HealthTotal.sleep) return formatNumber(value / 60);
    if (kind == HealthTotal.steps && value >= 10000) {
      return '${formatNumber(value / 1000)}k';
    }
    return formatNumber(value);
  }

  static String _semanticsLabel(TotalWeek week) {
    final title = switch (week.kind) {
      HealthTotal.steps => 'Steps',
      HealthTotal.distance => 'Distance',
      HealthTotal.calories => 'Active calories',
      HealthTotal.sleep => 'Sleep',
      HealthTotal.water => 'Water',
    };
    final parts = <String>[
      for (int i = 0; i < 7; i++)
        if (week.days[i] != null)
          '${weekDayLabels[i]} ${_formatDay(week.kind, week.days[i]!)}',
    ];
    if (parts.isEmpty) return '$title: No data';
    return '$title: ${parts.join(', ')}';
  }

  static String _formatDay(HealthTotal kind, double value) => switch (kind) {
        HealthTotal.steps => '${formatThousands(value.round())} steps',
        HealthTotal.distance => '${value.toStringAsFixed(1)} km',
        HealthTotal.calories => '${formatThousands(value.round())} kcal',
        HealthTotal.sleep => formatDuration(Duration(minutes: value.round())),
        HealthTotal.water => '${formatThousands(value.round())} ml',
      };
}

class _TotalBarColumn extends StatelessWidget {
  final double? value;
  final WeekAxisScale scale;

  const _TotalBarColumn({required this.value, required this.scale});

  static const _minBarHeight = 12.0;
  static const _radius = BorderRadius.all(Radius.circular(weekColumnWidth / 2));

  @override
  Widget build(BuildContext context) {
    final v = value;
    return Container(
      width: weekColumnWidth,
      height: weekPlotHeight,
      alignment: Alignment.bottomCenter,
      decoration: const BoxDecoration(
        color: AppColors.lilacPetalsDark,
        borderRadius: _radius,
      ),
      child: v == null
          ? null
          : Container(
              height: max(
                _minBarHeight,
                (scale.fractionOf(v) * weekPlotHeight).clamp(0, weekPlotHeight),
              ),
              decoration: const BoxDecoration(
                color: AppColors.violet,
                borderRadius: _radius,
              ),
            ),
    );
  }
}
