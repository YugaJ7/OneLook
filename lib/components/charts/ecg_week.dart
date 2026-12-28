import 'package:flutter/material.dart';
import 'package:onelook/components/charts/week_axis.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/data/models/health_reading.dart';
import 'package:onelook/data/utils/health_week.dart';

/// 7-day ECG status strip: check, alert, or no_data icon per day.
class EcgWeek extends StatelessWidget {
  final HealthWeek week;

  const EcgWeek(this.week, {super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: weekChartSemantics(week),
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final day in week.days)
                    SizedBox(
                      width: weekColumnWidth,
                      height: 24,
                      child: OverflowBox(maxWidth: 24, child: _buildIcon(day)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              const WeekDayAxis(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(DayValue? day) {
    if (day == null) return const AppIcon('no_data');
    return day.value == HealthReading.ecgNormal
        ? const AppIcon('check')
        : const AppIcon('alert', color: AppColors.alert);
  }
}
