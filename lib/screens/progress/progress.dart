import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/progress/metric_card.dart';
import 'package:onelook/components/progress/week_carousel.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';
import 'package:onelook/controllers/progress/progress_controller.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/screens/manager/changes_saved.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  ProgressController get _controller => Get.isRegistered<ProgressController>()
      ? Get.find<ProgressController>()
      : Get.put(ProgressController());

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            TopNav(
              title: 'Progress',
              onBack: () => goToTab(NavbarController.homeTab),
            ),
            Obx(() => WeekCarousel(
                  weeks: controller.weeks,
                  selected: controller.weekStart.value,
                  onSelect: controller.select,
                )),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                children: [
                  Obx(() {
                    if (controller.hasAnyData) {
                      return const SizedBox.shrink();
                    }
                    return _EmptyWeekBanner(
                      showLinkWatch: !controller.isWatchLinked,
                    );
                  }),
                  const _AnalysisTile(),
                  const SizedBox(height: 20),
                  Obx(() => Column(
                        children: [
                          for (final metric in HealthMetric.values) ...[
                            MetricCard(
                              week: controller.week(metric),
                              onTap: () => Get.toNamed(
                                '/health_details',
                                arguments: metric,
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ],
                      )),
                  const SizedBox(height: 20),
                  Obx(() => AppButton(
                        label: 'Download report',
                        variant: AppButtonVariant.secondary,
                        icon: AppButtonIcon.download,
                        isLoading: controller.isDownloading.value,
                        onPressed: controller.downloadReport,
                      )),
                  const SizedBox(height: 20),
                  Obx(() => AppButton(
                        label: 'Send to e-mail',
                        variant: AppButtonVariant.secondary,
                        icon: AppButtonIcon.email,
                        isLoading: controller.isEmailing.value,
                        onPressed: controller.emailReport,
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyWeekBanner extends StatelessWidget {
  final bool showLinkWatch;

  const _EmptyWeekBanner({required this.showLinkWatch});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            showLinkWatch
                ? 'No readings this week. Link your watch or log a reading.'
                : 'No readings this week. Open a chart to log one.',
            style:
                TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext2,
          ),
          if (showLinkWatch) ...[
            const SizedBox(height: 8),
            AppSmallButton(
              label: 'Link watch',
              onPressed: () => Get.toNamed('/watch'),
            ),
          ],
        ],
      ),
    );
  }
}

class _AnalysisTile extends StatelessWidget {
  const _AnalysisTile();

  static const _radius = BorderRadius.all(Radius.circular(10));

  @override
  Widget build(BuildContext context) {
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
          onTap: () => Get.toNamed('/health_analysis'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weekly analysis',
                        style:
                            TextStyles.withColor(textcolor: AppColors.deepBlue)
                                .headline3,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Steps, sleep, calories and what changed',
                        style:
                            TextStyles.withColor(textcolor: AppColors.darkGrey)
                                .bodytext3,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const AppIcon('arrow_right', color: AppColors.deepBlue),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
