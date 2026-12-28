import 'package:flutter/material.dart';
import 'package:onelook/components/charts/week_axis.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/data/models/health_reading.dart';
import 'package:onelook/data/utils/health_week.dart';

/// 7-day ECG status strip: check, alert, or no_data icon per day.
class EcgWeek extends StatelessWidget {
  final HealthWeek week;

  const EcgWeek(this.week, {super.key});

  @override
  Widget build(BuildContext context) {
    final labelStyle =
        TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext3;
    return Semantics(
      container: true,
      label: weekChartSemantics(week),
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              for (int i = 0; i < 7; i++)
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIcon(_iconName(week.days[i]), size: 24),
                      const SizedBox(height: 12),
                      Text(
                        weekDayLabels[i],
                        textAlign: TextAlign.center,
                        style: labelStyle,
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

  String _iconName(DayValue? day) {
    if (day == null) return 'no_data';
    return day.value == HealthReading.ecgNormal ? 'check' : 'alert';
  }
}
