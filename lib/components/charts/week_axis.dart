import 'dart:math' as math;

import 'package:flutter/material.dart';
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

/// Y-axis bounds and tick marks that grow to fit any out-of-range reading.
class WeekAxisScale {
  final double min;
  final double max;
  final List<double> ticks;

  const WeekAxisScale({
    required this.min,
    required this.max,
    required this.ticks,
  });

  factory WeekAxisScale.forMetric(HealthMetric metric, List<double> values) {
    final (baseMin, baseMax, baseTicks, step) = switch (metric) {
      HealthMetric.breathRate => (0.0, 24.0, [6.0, 12.0, 18.0], 6.0),
      HealthMetric.temperature => (34.0, 42.0, [36.0, 38.0, 40.0], 2.0),
      HealthMetric.heartRate => (40.0, 100.0, [40.0, 60.0, 80.0, 100.0], 20.0),
      HealthMetric.bloodPressure => (50.0, 200.0, [50.0, 100.0, 200.0], 50.0),
      HealthMetric.ecg => (0.0, 1.0, <double>[], 1.0),
    };
    if (values.isEmpty) {
      return WeekAxisScale(min: baseMin, max: baseMax, ticks: baseTicks);
    }
    final dataMin = values.reduce(math.min);
    final dataMax = values.reduce(math.max);
    var min = baseMin;
    var max = baseMax;
    while (dataMin < min) {
      min -= step;
    }
    while (dataMax > max) {
      max += step;
    }
    final ticks = [...baseTicks];
    if (dataMin < baseTicks.first) {
      ticks.insert(0, min);
    }
    if (dataMax > baseTicks.last) {
      ticks.add(max);
    }
    return WeekAxisScale(min: min, max: max, ticks: ticks);
  }

  /// Normalised vertical position in [0, 1] from the bottom of the chart.
  double fractionOf(double value) {
    if (max <= min) return 0;
    return ((value - min) / (max - min)).clamp(0.0, 1.0);
  }
}

/// Left-hand Y-axis labels positioned at each tick's exact vertical fraction.
class WeekYAxis extends StatelessWidget {
  final WeekAxisScale scale;
  final double height;
  final double width;

  const WeekYAxis({
    super.key,
    required this.scale,
    required this.height,
    this.width = 28,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext3;
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final tick in scale.ticks)
            Positioned(
              right: 4,
              bottom: scale.fractionOf(tick) * (height - 16),
              child: Text(formatNumber(tick), style: style),
            ),
        ],
      ),
    );
  }
}

/// Bottom row of Sun..Sat labels aligned with the 7 day columns.
class WeekDayAxis extends StatelessWidget {
  const WeekDayAxis({super.key});

  @override
  Widget build(BuildContext context) {
    final style = TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext3;
    return Row(
      children: [
        for (final day in weekDayLabels)
          Expanded(
            child: Text(
              day,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.visible,
              style: style,
            ),
          ),
      ],
    );
  }
}
