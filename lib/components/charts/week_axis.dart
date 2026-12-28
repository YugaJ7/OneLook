import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:onelook/components/design/page_insets.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/models/health_reading.dart';
import 'package:onelook/data/utils/health_week.dart';
import 'package:onelook/data/utils/number_label.dart';

const weekDayLabels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

/// Returns the design-system colour for a reading's level.
Color levelColor(HealthMetric metric, double value, {bool forDot = false}) =>
    switch (metric.levelOf(value)) {
      ReadingLevel.normal => AppColors.turquoise,
      ReadingLevel.borderline => AppColors.sunnyYellow,
      ReadingLevel.outOfRange => forDot ? AppColors.alert : AppColors.peach,
    };

/// Descriptive accessibility label listing all 7 days and their values.
String weekChartSemantics(HealthWeek week) {
  final parts = <String>[];
  for (int i = 0; i < 7; i++) {
    final day = week.days[i];
    final String val;
    if (day == null) {
      val = 'No data';
    } else if (week.metric == HealthMetric.ecg) {
      val = day.value == HealthReading.ecgNormal ? 'Normal' : 'Irregular';
    } else if (week.metric == HealthMetric.bloodPressure) {
      val =
          '${formatNumber(day.value)}/${day.second == null ? '-' : formatNumber(day.second!)} '
          '${week.metric.unit}';
    } else {
      val = '${formatNumber(day.value)} ${week.metric.unit}';
    }
    parts.add('${weekDayLabels[i]} $val');
  }
  return '${week.metric.title}: ${parts.join(', ')}';
}

/// Which values the bottom and the top of a chart stand for, and the values
/// written next to it. Grows to fit any reading.
class WeekAxisScale {
  final double min;
  final double max;
  final List<double> ticks;

  /// Every doubling takes the same space, so 50 to 100 is as tall as 100 to 200.
  final bool isLogarithmic;

  const WeekAxisScale({
    required this.min,
    required this.max,
    required this.ticks,
    this.isLogarithmic = false,
  });

  static const _maxTicks = 6;

  factory WeekAxisScale.forMetric(HealthMetric metric, List<double> values) =>
      switch (metric) {
        HealthMetric.breathRate =>
          WeekAxisScale._linear(4.25, 24, const [6, 12, 18], values),
        HealthMetric.temperature =>
          WeekAxisScale._linear(35.4, 42, const [36, 38, 40], values),
        HealthMetric.heartRate =>
          WeekAxisScale._linear(38.5, 108, const [40, 60, 80, 100], values),
        HealthMetric.bloodPressure => WeekAxisScale(
            min: values.fold(53.2, (low, v) => math.min(low, v * .95)),
            max: values.fold(217.3, (high, v) => math.max(high, v * 1.05)),
            ticks: const [50, 100, 200],
            isLogarithmic: true,
          ),
        HealthMetric.ecg => const WeekAxisScale(min: 0, max: 1, ticks: []),
      };

  /// [ticks] are evenly spaced; the scale is extended by whole steps.
  factory WeekAxisScale._linear(
      double min, double max, List<double> ticks, List<double> values) {
    final step = ticks[1] - ticks[0];
    final below = _stepsBeyond(
        min - values.fold(min, (low, v) => math.min(low, v)), step);
    final above = _stepsBeyond(
        values.fold(max, (high, v) => math.max(high, v)) - max, step);
    final all = [
      for (int i = -below; i < ticks.length + above; i++) ticks[0] + i * step,
    ];
    final skip = (all.length / _maxTicks).ceil();
    return WeekAxisScale(
      min: min - below * step,
      max: max + above * step,
      ticks: [for (int i = 0; i < all.length; i += skip) all[i]],
    );
  }

  static int _stepsBeyond(double distance, double step) =>
      (distance / step).ceil();

  /// Position from the bottom (0) to the top (1) of the chart.
  double fractionOf(double value) => isLogarithmic
      ? math.log(math.max(value, 1) / min) / math.log(max / min)
      : (value - min) / (max - min);
}

/// The size of the plot in the design, and where it starts next to the labels.
const weekPlotHeight = 136.0;
const weekPlotInset = 36.0;

/// Width of a day's column; the columns are spread over the plot.
const weekColumnWidth = 22.0;

/// The tick labels, centred on their values, with the plot next to them.
class WeekPlot extends StatelessWidget {
  final WeekAxisScale scale;
  final Widget child;
  final String Function(double) formatTick;

  const WeekPlot({
    super.key,
    required this.scale,
    required this.child,
    this.formatTick = formatNumber,
  });

  static const _labelInset = 11.0;

  @override
  Widget build(BuildContext context) {
    final style = TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext3;
    return Column(
      children: [
        SizedBox(
          height: weekPlotHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: weekPlotInset,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (final tick in scale.ticks)
                      Positioned(
                        right: _labelInset,
                        top: weekPlotHeight * (1 - scale.fractionOf(tick)),
                        child: FractionalTranslation(
                          translation: const Offset(0, -.5),
                          child: Text(formatTick(tick),
                              textScaler: labelScaler(context), style: style),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const Padding(
          padding: EdgeInsets.only(left: weekPlotInset),
          child: WeekDayAxis(),
        ),
      ],
    );
  }
}

/// Sun to Sat, each centred under its column.
class WeekDayAxis extends StatelessWidget {
  const WeekDayAxis({super.key});

  @override
  Widget build(BuildContext context) {
    final style = TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext3;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columnSpace = (constraints.maxWidth - weekColumnWidth) / 6;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final day in weekDayLabels)
              SizedBox(
                width: weekColumnWidth,
                height: labelScaler(context).scale(18),
                child: OverflowBox(
                  maxWidth: columnSpace,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(day,
                        textScaler: labelScaler(context), style: style),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
