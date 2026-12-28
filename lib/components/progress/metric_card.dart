import 'package:flutter/material.dart';
import 'package:onelook/components/charts/metric_chart.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/utils/health_week.dart';

/// Card on the Progress tab showing one metric's header and weekly chart.
class MetricCard extends StatelessWidget {
  final HealthWeek week;
  final VoidCallback onTap;

  const MetricCard({
    super.key,
    required this.week,
    required this.onTap,
  });

  static const _radius = BorderRadius.all(Radius.circular(10));

  @override
  Widget build(BuildContext context) {
    final metric = week.metric;
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: _radius,
        boxShadow: [
          BoxShadow(
            color: AppColors.tileShadow,
            blurRadius: 40,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: AppColors.white,
        borderRadius: _radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(metric),
                SizedBox(height: metric == HealthMetric.ecg ? 34 : 20),
                MetricChart(week),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(HealthMetric metric) {
    final styles = TextStyles.withColor(textcolor: AppColors.deepBlue);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset('assets/icons/${metric.icon}.png', width: 44, height: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(metric.title, style: styles.headline3),
              if (metric == HealthMetric.bloodPressure) ...[
                const SizedBox(height: 2),
                const BloodPressureLegend(),
              ] else if (metric != HealthMetric.ecg) ...[
                const SizedBox(height: 2),
                Text(metric.unitName, style: styles.bodytext3),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        const AppIcon('arrow_right', color: AppColors.deepBlue),
      ],
    );
  }
}

/// Inline legend for Systolic and Diastolic lines.
class BloodPressureLegend extends StatelessWidget {
  const BloodPressureLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final style = TextStyles.withColor(textcolor: AppColors.deepBlue).bodytext3;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 20,
      runSpacing: 4,
      children: [
        _LegendItem(label: 'Systolic', color: AppColors.violet, style: style),
        _LegendItem(
            label: 'Diastolic', color: AppColors.turquoise, style: style),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final String label;
  final Color color;
  final TextStyle style;

  const _LegendItem({
    required this.label,
    required this.color,
    required this.style,
  });

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: style),
          const SizedBox(width: 8),
          Container(
            width: 33,
            height: 2.5,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      );
}
