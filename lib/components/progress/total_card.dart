import 'package:flutter/material.dart';
import 'package:onelook/components/charts/total_bar_chart.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/data/models/daily_total.dart';
import 'package:onelook/data/utils/number_label.dart';
import 'package:onelook/data/utils/progress.dart';
import 'package:onelook/data/utils/total_week.dart';

/// Card showing one [HealthTotal]'s weekly average, change and bar chart.
class TotalCard extends StatelessWidget {
  final TotalWeek week;
  final TotalWeek? previous;

  const TotalCard({super.key, required this.week, this.previous});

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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Header(week: week, previous: previous),
              const SizedBox(height: 16),
              TotalBarChart(week),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final TotalWeek week;
  final TotalWeek? previous;

  const _Header({required this.week, required this.previous});

  String get _title => switch (week.kind) {
        HealthTotal.steps => 'Steps',
        HealthTotal.distance => 'Distance',
        HealthTotal.calories => 'Active calories',
        HealthTotal.sleep => 'Sleep',
        HealthTotal.water => 'Water',
      };

  String? get _averageLabel {
    final avg = week.average;
    if (avg == null) return null;
    return switch (week.kind) {
      HealthTotal.steps => '${formatThousands(avg.round())} a day',
      HealthTotal.distance => '${avg.toStringAsFixed(1)} km a day',
      HealthTotal.calories => '${formatThousands(avg.round())} kcal a day',
      HealthTotal.sleep =>
        '${formatDuration(Duration(minutes: avg.round()))} a night',
      HealthTotal.water => '${formatThousands(avg.round())} ml a day',
    };
  }

  String? get _changeLabel {
    final prev = previous;
    if (prev == null) return null;
    final change = week.changeFrom(prev);
    if (change == null) return null;
    final percent = (change * 100).round();
    final sign = percent > 0 ? '+' : '';
    return '$sign$percent% vs. week before';
  }

  @override
  Widget build(BuildContext context) {
    final blue = TextStyles.withColor(textcolor: AppColors.deepBlue);
    final grey = TextStyles.withColor(textcolor: AppColors.darkGrey);
    final avg = _averageLabel;
    final change = _changeLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_title, style: blue.headline3),
        if (avg != null || change != null) ...[
          const SizedBox(height: 2),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 2,
              children: [
                if (avg != null) Text(avg, style: blue.bodytext2),
                if (change != null) Text(change, style: grey.bodytext3),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
