import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/charts/metric_chart.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/progress/metric_card.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/progress/progress_controller.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/utils/insights.dart';
import 'package:onelook/data/utils/week_label.dart';
import 'package:onelook/data/utils/week_report.dart';

class HealthDetailsScreen extends StatelessWidget {
  final HealthMetric metric;

  const HealthDetailsScreen({super.key, required this.metric});

  ProgressController get _controller => Get.isRegistered<ProgressController>()
      ? Get.find<ProgressController>()
      : Get.put(ProgressController());

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final insight = metricInsights[metric]!;
    final blue = TextStyles.withColor(textcolor: AppColors.deepBlue);
    final grey = TextStyles.withColor(textcolor: AppColors.darkGrey);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: [
            const Align(
              alignment: Alignment.centerRight,
              child: CloseIconButton(),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Image.asset('assets/icons/${metric.icon}.png',
                  width: 44, height: 44),
            ),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text('${metric.title} details', style: blue.headline2),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const AppIcon('calendar', size: 16, color: AppColors.darkGrey),
                const SizedBox(width: 8),
                Obx(() => Text(
                      weekRange(controller.weekStart.value),
                      style: grey.bodytext3,
                    )),
              ],
            ),
            const SizedBox(height: 20),
            _ChartCard(metric: metric, controller: controller),
            const SizedBox(height: 20),
            Text('Weekly summary', style: blue.headline3),
            const SizedBox(height: 8),
            Text(insight.description, style: grey.bodytext3),
            Obx(() {
              final week = controller.week(metric);
              if (week.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('Weekly average: ${formatWeekAverage(week)}',
                    style: blue.bodytext3Bold),
              );
            }),
            const SizedBox(height: 20),
            Text('Insights for you', style: blue.headline3),
            const SizedBox(height: 8),
            for (int i = 0; i < insight.tips.length; i++)
              NumberedRow(number: i + 1, text: insight.tips[i]),
            const SizedBox(height: 16),
            Text(insightsDisclaimer, style: grey.bodytext3),
            const SizedBox(height: 24),
            AppButton(
              label: 'Log a reading',
              variant: AppButtonVariant.secondary,
              icon: AppButtonIcon.add,
              onPressed: () => Get.toNamed('/log_reading', arguments: metric),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final HealthMetric metric;
  final ProgressController controller;

  const _ChartCard({required this.metric, required this.controller});

  static const _radius = BorderRadius.all(Radius.circular(10));

  @override
  Widget build(BuildContext context) {
    final grey = TextStyles.withColor(textcolor: AppColors.darkGrey);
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (metric.unit.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(metric.unit, style: grey.bodytext3),
                      if (metric == HealthMetric.bloodPressure)
                        const BloodPressureLegend(),
                    ],
                  ),
                ),
              Obx(() => MetricChart(controller.week(metric))),
            ],
          ),
        ),
      ),
    );
  }
}
