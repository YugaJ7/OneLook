import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:onelook/components/charts/week_axis.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/models/health_reading.dart';
import 'package:onelook/data/utils/health_week.dart';
import 'package:onelook/data/utils/week_label.dart';
import 'package:onelook/data/utils/week_report.dart';

void main() {
  group('week_label', () {
    test('formats same-month week title with en dash', () {
      expect(weekTitle(DateTime(2026, 7, 25)), '25 \u2013 31 July');
    });

    test('formats cross-month week title with both months', () {
      expect(weekTitle(DateTime(2026, 6, 28)), '28 June \u2013 4 July');
    });

    test('formats short title and numeric range', () {
      expect(weekShortTitle(DateTime(2026, 7, 18)), '18 - 24');
      expect(weekRange(DateTime(2026, 7, 25)), '07/25 - 07/31');
    });
  });

  group('week_report', () {
    final start = DateTime(2026, 7, 19); // Sunday
    final readings = [
      HealthReading(
        metric: HealthMetric.breathRate,
        value: 15,
        takenAt: DateTime(2026, 7, 19, 9),
      ),
      HealthReading(
        metric: HealthMetric.breathRate,
        value: 17,
        takenAt: DateTime(2026, 7, 21, 9),
      ),
    ];
    final weeks = [
      for (final m in HealthMetric.values) HealthWeek.from(m, readings, start),
    ];

    test('text report includes real readings and marks gaps as No data', () {
      final text = buildWeekReportText(start, weeks);
      expect(text, contains('OneLook Weekly Health Report'));
      expect(text, contains('19 - 25 July (07/19 - 07/25)'));
      expect(text, contains('Sun: 15 BrPM'));
      expect(text, contains('Mon: No data'));
      expect(text, contains('Tue: 17 BrPM'));
      expect(text, contains('Weekly average: 16 BrPM'));
    });

    test('PDF bytes start with %PDF', () async {
      final bytes = await buildWeekReportPdf(start, weeks);
      expect(bytes.length, greaterThan(100));
      expect(ascii.decode(bytes.sublist(0, 4)), '%PDF');
    });
  });

  group('WeekAxisScale', () {
    test('grows when values exceed default bounds', () {
      final scale = WeekAxisScale.forMetric(HealthMetric.breathRate, [30]);
      expect(scale.max, greaterThanOrEqualTo(30));
      expect(scale.ticks, [6, 12, 18, 24]);
    });

    test('keeps the scale of the design for usual values', () {
      final scale =
          WeekAxisScale.forMetric(HealthMetric.heartRate, [52, 47, 99]);
      expect((scale.min, scale.max), (38.5, 108));
      expect(scale.ticks, [40, 60, 80, 100]);
    });

    test('leaves out ticks when there is no room for all of them', () {
      final scale = WeekAxisScale.forMetric(HealthMetric.heartRate, [30, 220]);
      expect(scale.min, lessThanOrEqualTo(30));
      expect(scale.max, greaterThanOrEqualTo(220));
      expect(scale.ticks.length, lessThanOrEqualTo(6));
    });

    test('gives every doubling of the blood pressure the same space', () {
      final scale =
          WeekAxisScale.forMetric(HealthMetric.bloodPressure, [120, 80]);
      final low = scale.fractionOf(100) - scale.fractionOf(50);
      final high = scale.fractionOf(200) - scale.fractionOf(100);
      expect(low, closeTo(high, .001));
      expect(scale.fractionOf(45), lessThan(0));
      final wider =
          WeekAxisScale.forMetric(HealthMetric.bloodPressure, [240, 45]);
      expect(wider.fractionOf(45), greaterThanOrEqualTo(0));
      expect(wider.fractionOf(240), lessThanOrEqualTo(1));
    });
  });
}
