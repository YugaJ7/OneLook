import 'package:flutter/material.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/models/health_reading.dart';

/// The latest reading of one vital sign.
class HealthCard extends StatelessWidget {
  final HealthMetric metric;
  final HealthReading? reading;
  final VoidCallback onTap;

  const HealthCard({
    super.key,
    required this.metric,
    required this.reading,
    required this.onTap,
  });

  static const _colors = {
    HealthMetric.breathRate: AppColors.violetLight,
    HealthMetric.heartRate: AppColors.waterLight,
    HealthMetric.bloodPressure: AppColors.peachLight,
    HealthMetric.ecg: AppColors.sunnyYellowLight,
    HealthMetric.temperature: AppColors.babyBlueLight,
  };

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Material(
          color: _colors[metric],
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              width: 120,
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset('assets/icons/${metric.icon}.png',
                          width: 44, height: 44),
                      const AppIcon('arrow_right'),
                    ],
                  ),
                  const Spacer(),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                        metric == HealthMetric.ecg ? 'ECG' : metric.title,
                        style:
                            TextStyles.withColor(textcolor: AppColors.coldGrey)
                                .bodytext3),
                  ),
                  const SizedBox(height: 7),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(reading?.label ?? 'No data',
                        style:
                            TextStyles.withColor(textcolor: AppColors.deepBlue)
                                .headline3),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
