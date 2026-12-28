import 'package:flutter_test/flutter_test.dart';
import 'package:onelook/data/models/activity_session.dart';
import 'package:onelook/data/models/daily_total.dart';
import 'package:onelook/data/utils/health_analysis.dart';
import 'package:onelook/data/utils/sleep.dart';
import 'package:onelook/data/utils/total_week.dart';

// A Sunday.
final _start = DateTime(2026, 7, 5);
final _later = DateTime(2026, 8);

TotalWeek _week(HealthTotal kind, List<double?> days, {int? todayIndex}) =>
    TotalWeek(kind, _start, days, todayIndex: todayIndex);

List<double?> _every(double value) => List.filled(7, value);

HealthAnalysis _analysis({
  List<TotalWeek> totals = const [],
  List<TotalWeek> previous = const [],
  List<ActivitySession> sessions = const [],
  int? waterTargetMl,
}) =>
    HealthAnalysis(
      totals: {for (final week in totals) week.kind: week},
      previousTotals: {for (final week in previous) week.kind: week},
      sessions: sessions,
      waterTargetMl: waterTargetMl,
    );

void main() {
  group('sleepPerDay', () {
    test('counts a night on the day it ends', () {
      final sleep = sleepPerDay([
        (from: DateTime(2026, 7, 5, 23), to: DateTime(2026, 7, 6, 7)),
      ]);

      expect(sleep.single.day, DateTime(2026, 7, 6));
      expect(sleep.single.value, 480);
    });

    test('counts a night from two devices once', () {
      final sleep = sleepPerDay([
        (from: DateTime(2026, 7, 6), to: DateTime(2026, 7, 6, 7)),
        (from: DateTime(2026, 7, 6, 1), to: DateTime(2026, 7, 6, 8)),
        (from: DateTime(2026, 7, 6, 2), to: DateTime(2026, 7, 6, 3)),
      ]);

      expect(sleep.single.value, 480);
    });

    test('adds a nap and ignores empty spans', () {
      final sleep = sleepPerDay([
        (from: DateTime(2026, 7, 6, 14), to: DateTime(2026, 7, 6, 14, 30)),
        (from: DateTime(2026, 7, 6), to: DateTime(2026, 7, 6, 7)),
        (from: DateTime(2026, 7, 6, 9), to: DateTime(2026, 7, 6, 9)),
      ]);

      expect(sleep.single.value, 450);
    });
  });

  group('TotalWeek', () {
    test('adds up what several sources report for a day', () {
      final week = TotalWeek.from(
        HealthTotal.water,
        [
          DailyTotal(HealthTotal.water, DateTime(2026, 7, 5, 9), 250),
          DailyTotal(HealthTotal.water, DateTime(2026, 7, 5, 12), 500),
          DailyTotal(HealthTotal.steps, _start, 4000),
          DailyTotal(HealthTotal.water, DateTime(2026, 7, 12), 900),
        ],
        _start,
        _later,
      );

      expect(week.days, [750, null, null, null, null, null, null]);
      expect(week.todayIndex, isNull);
    });

    test('leaves the unfinished day out of the average', () {
      final days = [6000.0, 8000.0, 100.0, null, null, null, null];

      expect(_week(HealthTotal.steps, days, todayIndex: 2).average, 7000);
      expect(_week(HealthTotal.steps, days).average, 4700);
    });

    test('counts the night before today', () {
      final week = _week(
          HealthTotal.sleep, [400, 500, null, null, null, null, null],
          todayIndex: 1);

      expect(week.average, 450);
    });

    test('needs three days in both weeks to compare', () {
      final full = _week(HealthTotal.steps, _every(1100));
      final short =
          _week(HealthTotal.steps, [1000, 1000, null, null, null, null, null]);

      expect(full.changeFrom(_week(HealthTotal.steps, _every(1000))),
          closeTo(.1, .001));
      expect(full.changeFrom(short), isNull);
      expect(short.changeFrom(full), isNull);
    });
  });

  group('insights', () {
    test('there are none without data', () {
      expect(_analysis().insights, isEmpty);
    });

    test('tell when steps went down', () {
      final insight = _analysis(
        totals: [_week(HealthTotal.steps, _every(4000))],
        previous: [_week(HealthTotal.steps, _every(8000))],
      ).insights.single;

      expect(insight.tone, InsightTone.notice);
      expect(insight.title, '50% fewer steps than the week before');
    });

    test('tell when sleep is short', () {
      final short = _analysis(totals: [_week(HealthTotal.sleep, _every(390))])
          .insights
          .single;
      final enough = _analysis(totals: [_week(HealthTotal.sleep, _every(420))])
          .insights
          .single;

      expect(short.tone, InsightTone.notice);
      expect(enough.tone, InsightTone.good);
    });

    test('compare exercise with 150 minutes a week', () {
      final insight = _analysis(sessions: [
        ActivitySession(
          form: 'Running',
          startedAt: _start,
          elapsed: const Duration(minutes: 100),
          calories: 0,
        ),
      ]).insights.single;

      expect(insight.title, '100 active minutes');
      expect(insight.text, startsWith('50 more'));
    });

    test('mention water only when there is a goal', () {
      final water = _week(HealthTotal.water, _every(1500));

      expect(_analysis(totals: [water]).insights, isEmpty);
      expect(
          _analysis(totals: [water], waterTargetMl: 2000).insights.single.tone,
          InsightTone.notice);
    });
  });
}
