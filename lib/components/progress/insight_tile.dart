import 'package:flutter/material.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/data/utils/health_analysis.dart';

/// Displays one [HealthInsight] with a tone dot and accessible tone label.
class InsightTile extends StatelessWidget {
  final HealthInsight insight;

  const InsightTile({super.key, required this.insight});

  static const _radius = BorderRadius.all(Radius.circular(10));

  Color get _dotColor => switch (insight.tone) {
        InsightTone.good => AppColors.turquoise,
        InsightTone.neutral => AppColors.violet,
        InsightTone.notice => AppColors.alert,
      };

  String get _toneLabel => switch (insight.tone) {
        InsightTone.good => 'Good',
        InsightTone.neutral => 'Info',
        InsightTone.notice => 'Attention',
      };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$_toneLabel: ${insight.title}. ${insight.text}',
      child: ExcludeSemantics(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: AppColors.lilacPetals,
            borderRadius: _radius,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 7),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      insight.title,
                      style: TextStyles.withColor(textcolor: AppColors.deepBlue)
                          .headline3,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      insight.text,
                      style: TextStyles.withColor(textcolor: AppColors.darkGrey)
                          .bodytext2,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
