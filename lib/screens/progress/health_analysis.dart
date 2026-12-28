import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/progress/insight_tile.dart';
import 'package:onelook/components/progress/total_card.dart';
import 'package:onelook/components/progress/week_carousel.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/progress/progress_controller.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/models/daily_total.dart';
import 'package:onelook/data/services/health_source.dart';

/// Weekly analysis of fitness, sleep, water and vital signs.
class HealthAnalysisScreen extends StatelessWidget {
  const HealthAnalysisScreen({super.key});

  ProgressController get _controller => Get.isRegistered<ProgressController>()
      ? Get.find<ProgressController>()
      : Get.put(ProgressController());

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final tracker = Get.find<TrackerController>();
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            const TopNav(title: 'Weekly analysis'),
            Obx(() => WeekCarousel(
                  weeks: controller.weeks,
                  selected: controller.weekStart.value,
                  onSelect: controller.select,
                )),
            Expanded(
              child: Obx(() {
                final analysis =
                    tracker.analyzeWeek(controller.weekStart.value);
                final isLinked = tracker.healthLink.value == HealthLink.linked;
                final needsMoreData =
                    isLinked && !tracker.canReadAllHealth.value;
                final insights = analysis.insights;
                final nonEmptyTotals = [
                  for (final kind in HealthTotal.values)
                    if (analysis.totals[kind] != null &&
                        !analysis.totals[kind]!.isEmpty)
                      analysis.totals[kind]!,
                ];
                final isEmpty = insights.isEmpty && nonEmptyTotals.isEmpty;

                return ListView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                  children: [
                    if (needsMoreData)
                      _PromptBanner(
                        text:
                            'Allow distance, calories, sleep and water for a fuller analysis.',
                        buttonLabel: 'Allow more data',
                        onPressed: tracker.linkHealth,
                      ),
                    if (isEmpty)
                      _PromptBanner(
                        text: 'No fitness data for this week yet.',
                        buttonLabel: isLinked ? null : 'Link watch',
                        onPressed:
                            isLinked ? null : () => Get.toNamed('/watch'),
                      ),
                    if (insights.isNotEmpty) ...[
                      Semantics(
                        header: true,
                        child: Text(
                          'Insights',
                          style: TextStyles.withColor(
                                  textcolor: AppColors.deepBlue)
                              .headline3,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final insight in insights) ...[
                        InsightTile(insight: insight),
                        const SizedBox(height: 12),
                      ],
                      const SizedBox(height: 8),
                    ],
                    for (final week in nonEmptyTotals) ...[
                      TotalCard(
                        week: week,
                        previous: analysis.previousTotals[week.kind],
                      ),
                      const SizedBox(height: 20),
                    ],
                    if (!isEmpty)
                      Text(
                        'These figures are for information and are not medical advice.',
                        style:
                            TextStyles.withColor(textcolor: AppColors.darkGrey)
                                .bodytext3,
                      ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromptBanner extends StatelessWidget {
  final String text;
  final String? buttonLabel;
  final VoidCallback? onPressed;

  const _PromptBanner({
    required this.text,
    this.buttonLabel,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style:
                TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext2,
          ),
          if (buttonLabel != null) ...[
            const SizedBox(height: 8),
            AppSmallButton(label: buttonLabel!, onPressed: onPressed),
          ],
        ],
      ),
    );
  }
}
