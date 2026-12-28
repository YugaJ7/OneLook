import 'package:flutter/material.dart';
import 'package:onelook/components/charts/ecg_week.dart';
import 'package:onelook/components/charts/week_bar_chart.dart';
import 'package:onelook/components/charts/week_line_chart.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/utils/health_week.dart';

/// Picks the chart widget appropriate for [week.metric].
class MetricChart extends StatelessWidget {
  final HealthWeek week;

  const MetricChart(this.week, {super.key});

  @override
  Widget build(BuildContext context) => switch (week.metric) {
        HealthMetric.breathRate ||
        HealthMetric.temperature =>
          WeekBarChart(week),
        HealthMetric.heartRate ||
        HealthMetric.bloodPressure =>
          WeekLineChart(week),
        HealthMetric.ecg => EcgWeek(week),
      };
}
