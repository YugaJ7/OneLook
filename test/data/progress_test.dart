import 'package:flutter_test/flutter_test.dart';
import 'package:onelook/data/models/activity_model.dart';
import 'package:onelook/data/models/daily_total.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/models/health_reading.dart';
import 'package:onelook/data/utils/health_week.dart';
import 'package:onelook/data/utils/number_label.dart';
import 'package:onelook/data/utils/progress.dart';

import '../support/fakes.dart';

void main() {
  final now = DateTime(2026, 7, 15, 18); // A Wednesday.
  final sunday = DateTime(2026, 7, 12);

  group('activity progress', () {
    test('counts only today and sorts by start time', () {
      final result = activityProgress([
        activity(form: 'Yoga', timeOfDay: 'Evening'),
        activity(),
      ], [
        session(at: now),
        session(at: now.subtract(const Duration(days: 1))),
      ], now);
      expect(result.map((p) => (p.activity.form, p.elapsed.inMinutes)),
          [('Walking', 10), ('Yoga', 0)]);
      expect(result.first.value, closeTo(1 / 3, 0.001));
    });

    test('fills the earlier of two equal activities first', () {
      final result = activityProgress(
        [activity(timeOfDay: 'Night'), activity()],
        [session(at: now, elapsed: const Duration(minutes: 40))],
        now,
      );
      expect(result.map((p) => p.isDone), [true, false]);
      expect(result.last.elapsed.inMinutes, 10);
      expect(result.last.remaining.inMinutes, 20);
    });

    test('any time completes an activity without a planned duration', () {
      final legacy = [activity(duration: 'soon')];
      expect(activityProgress(legacy, [], now).single.isDone, isFalse);
      expect(activityProgress(legacy, [session(at: now)], now).single.isDone,
          isTrue);
    });
  });

  group('goal progress', () {
    final sessions = [
      session(at: now),
      session(at: sunday),
      session(at: sunday.subtract(const Duration(hours: 1))),
      session(at: DateTime(2026, 6, 30)),
    ];
    int? current(GoalKind kind, GoalRange range) =>
        goalProgress(goal(kind: kind, range: range), sessions, const {}, now)
            .current;

    test('adds up the period, with weeks starting on Sunday', () {
      expect(current(GoalKind.exercise, GoalRange.daily), 10);
      expect(current(GoalKind.exercise, GoalRange.weekly), 20);
      expect(current(GoalKind.exercise, GoalRange.monthly), 30);
      expect(current(GoalKind.calories, GoalRange.weekly), 100);
    });

    test('counts measured calories, but no exercise twice', () {
      GoalProgress progress(List<DailyTotal> measured) => goalProgress(
          goal(kind: GoalKind.calories, range: GoalRange.weekly),
          sessions,
          const {},
          now,
          measured: measured);
      DailyTotal calories(DateTime day, double value) =>
          DailyTotal(HealthTotal.calories, day, value);
      final today = DateTime(now.year, now.month, now.day);
      final before = GoalRange.weekly.startOf(now);
      final lastWeek = DateTime(before.year, before.month, before.day - 1);

      // 50 kcal a day are estimated for the exercises of two days.
      expect(progress([calories(today, 30)]).current, 100);
      expect(progress([calories(today, 80)]).current, 130);
      expect(progress([calories(today, 30), calories(today, 50)]).current, 130);
      expect(progress([calories(lastWeek, 900)]).current, 100);
      expect(
          progress([DailyTotal(HealthTotal.steps, today, 900)]).current, 100);
    });

    test('steps are unknown until they can be read', () {
      final unknown = goalProgress(goal(), sessions, const {}, now);
      expect(
          (unknown.current, unknown.value, unknown.isDone), (null, 0, false));
      final known =
          goalProgress(goal(), sessions, {GoalRange.daily: 12000}, now);
      expect((known.value, known.isDone), (1, true));
    });
  });

  group('health week', () {
    HealthReading reading(HealthMetric metric, double value, int day,
            [double? second]) =>
        HealthReading(
            metric: metric,
            value: value,
            secondValue: second,
            takenAt: sunday.add(Duration(days: day, hours: 9)));

    test('averages each day and leaves gaps empty', () {
      final week = HealthWeek.from(
          HealthMetric.bloodPressure,
          [
            reading(HealthMetric.bloodPressure, 120, 0, 80),
            reading(HealthMetric.bloodPressure, 110, 0, 70),
            reading(HealthMetric.bloodPressure, 100, 6),
            reading(HealthMetric.bloodPressure, 200, 7),
            reading(HealthMetric.heartRate, 70, 1),
          ],
          sunday);
      expect(week.days.first, (value: 115.0, second: 75.0));
      expect(week.days.last, (value: 100.0, second: null));
      expect(week.days.sublist(1, 6), everyElement(isNull));
      expect(week.average, 107.5);
    });

    test('one irregular ECG marks the day', () {
      final week = HealthWeek.from(
          HealthMetric.ecg,
          [
            reading(HealthMetric.ecg, HealthReading.ecgNormal, 2),
            reading(HealthMetric.ecg, HealthReading.ecgIrregular, 2),
          ],
          sunday);
      expect(week.days[2]!.value, HealthReading.ecgIrregular);
    });
  });

  test('formats numbers and durations', () {
    expect([5, 1000, 10000, 1234567].map(formatThousands),
        ['5', '1 000', '10 000', '1 234 567']);
    expect(
        const [
          Duration(seconds: 30),
          Duration(minutes: 45),
          Duration(hours: 2),
          Duration(hours: 2, minutes: 12)
        ].map(formatDuration),
        ['30s', '45min', '2h', '2h 12min']);
    expect(formatClock(const Duration(seconds: 192)), '03:12');
    expect(formatClock(const Duration(hours: 1, seconds: 5)), '1:00:05');
  });

  test('damaged documents fall back to usable values', () {
    final broken = Goal.fromMap('g', {'kind': 'flying', 'target': -5});
    expect((broken.kind, broken.target), (GoalKind.walking, 10000));
    expect(ActivityModel.fromMap('a', {'form': 3}).startMinutes, 480);
    expect(() => HealthReading.fromMap('r', {'metric': 'heartRate'}),
        throwsFormatException);
  });

  test('levels follow the normal ranges', () {
    expect([72.0, 110.0, 180.0].map(HealthMetric.heartRate.levelOf), [
      ReadingLevel.normal,
      ReadingLevel.borderline,
      ReadingLevel.outOfRange
    ]);
  });
}
