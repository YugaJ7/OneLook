import 'package:flutter_test/flutter_test.dart';
import 'package:onelook/data/models/activity_model.dart';
import 'package:onelook/data/models/activity_session.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/data/models/hydration_plan.dart';
import 'package:onelook/data/models/notification_settings.dart';
import 'package:onelook/data/models/planned_reminder.dart';
import 'package:onelook/data/models/supplement_model.dart';
import 'package:onelook/data/utils/reminder_planner.dart';

import '../support/fakes.dart';

const _none = NotificationSettings(
  generalProgress: false,
  unfinishedActivity: false,
  dailyGoalProgress: false,
  goalCompletion: false,
  dailyReports: false,
  monthlyReports: false,
);

void main() {
  final now = DateTime(2026, 7, 28, 7);

  List<PlannedReminder> plan({
    List<ActivityModel> activities = const [],
    List<SupplementModel> supplements = const [],
    List<ActivitySession> sessions = const [],
    List<Goal> goals = const [],
    NotificationSettings settings = _none,
    DateTime? at,
    int maxReminders = 50,
  }) =>
      ReminderPlanner(
        activities: activities,
        supplements: supplements,
        sessions: sessions,
        openGoals: goals,
        settings: settings,
        now: at ?? now,
        daysAhead: 7,
        maxReminders: maxReminders,
      ).plan();

  ActivityModel withReminders({String time = '08:00'}) => ActivityModel(
        form: 'Yoga',
        timeOfDay: ActivityModel.customTimeOption,
        customTime: time,
        duration: '0h 30m',
        reminderBefore: true,
        reminderAfter: true,
        createdAt: now,
      );

  test('reminds before and after the planned time, on each of the next days',
      () {
    final times = plan(activities: [withReminders()]).map((r) => r.at);
    expect(times, hasLength(14));
    expect(times.take(3), [
      DateTime(2026, 7, 28, 7, 50),
      DateTime(2026, 7, 28, 8, 30),
      DateTime(2026, 7, 29, 7, 50),
    ]);
  });

  test('says nothing more about what is already done today', () {
    final reminders = plan(
      activities: [withReminders()],
      sessions: [
        session(form: 'Yoga', at: now, elapsed: const Duration(minutes: 30))
      ],
    );
    expect(reminders.first.at, DateTime(2026, 7, 29, 7, 50));
  });

  test('a time just after midnight is announced the evening before', () {
    final reminders = plan(activities: [withReminders(time: '00:05')]);
    expect(reminders.map((r) => r.at), contains(DateTime(2026, 7, 28, 23, 55)));
  });

  test('doses follow their own days and stop when they run out', () {
    final reminders = plan(supplements: [
      SupplementModel.fromMap('s', {
        ...supplement(days: 3, createdAt: now).toMap(),
        'reminderAfter': true,
        'tracking': [
          {'dose_0': true},
          {'dose_0': false},
          {'dose_0': false},
        ],
      })
    ]);
    expect(reminders.map((r) => r.at),
        [DateTime(2026, 7, 29, 8, 30), DateTime(2026, 7, 30, 8, 30)]);
    expect(reminders.first.body, contains('Vitamin D'));
  });

  test('each setting controls its own reminders', () {
    final tasks = [activity()];
    int count(NotificationSettings settings) =>
        plan(activities: tasks, settings: settings).length;
    expect(count(_none), 0);
    expect(count(_none.copyWith(generalProgress: true)), 14);
    expect(count(_none.copyWith(unfinishedActivity: true)), 7);
    expect(count(_none.copyWith(dailyReports: true)), 7);
    expect(count(_none.copyWith(monthlyReports: true)), 1); // 1 August.
    expect(count(const NotificationSettings(isEnabled: false)), 0);
  });

  test('goals are mentioned twice a day when they ask for it', () {
    final wanted = Goal.fromMap('g',
        {...goal().toMap(), 'reminderBefore': true, 'reminderAfter': true});
    final settings = _none.copyWith(dailyGoalProgress: true);
    expect(plan(goals: [wanted], settings: settings), hasLength(14));
    expect(plan(goals: [goal()], settings: settings), isEmpty);
  });

  test('keeps the soonest reminders when there are too many', () {
    final many = [
      for (int hour = 10; hour < 20; hour++) withReminders(time: '$hour:00')
    ];
    final reminders = plan(activities: many);
    expect(reminders, hasLength(50));
    expect(reminders.first.at, DateTime(2026, 7, 28, 9, 50));
  });

  test('drinking does not push medication out', () {
    final reminders = ReminderPlanner(
      activities: const [],
      supplements: [
        supplement(
            times: ['8:00 PM'],
            days: 14,
            createdAt: now,
            isMedication: true,
            reminderBefore: true)
      ],
      sessions: const [],
      openGoals: const [],
      hydration: const HydrationPlan(intervalMinutes: 60),
      settings: _none,
      now: now,
      maxReminders: 50,
    ).plan();
    final doses =
        reminders.where((r) => r.category == ReminderCategory.medication);

    expect(reminders, hasLength(50));
    expect(doses.length, greaterThan(10));
  });

  test("yesterday's late reminder survives midnight", () {
    final reminders = plan(
        activities: [withReminders(time: '23:45')],
        at: DateTime(2026, 7, 29, 0, 5));

    expect(reminders.first.at, DateTime(2026, 7, 29, 0, 15));
  });

  test('a reminder keeps its number when others go', () {
    final reminders = plan(activities: [withReminders()]);
    final all = numberReminders(reminders);
    final rest = numberReminders(reminders.skip(3).toList());

    expect(all, hasLength(reminders.length));
    expect(rest.entries.every((e) => all[e.key] == e.value), isTrue);
  });

  test('a reached goal is quiet until its next period', () {
    final daily =
        Goal.fromMap('g', {...goal().toMap(), 'reminderBefore': true});
    final times = ReminderPlanner(
      activities: const [],
      supplements: const [],
      sessions: const [],
      openGoals: const [],
      reachedGoals: [daily],
      settings: _none.copyWith(dailyGoalProgress: true),
      now: now,
      daysAhead: 7,
    ).plan().map((r) => r.at);
    expect(times.first, DateTime(2026, 7, 29, 10));
    expect(times, hasLength(6));
  });

  group('certain days', () {
    // 28 July 2026 is a Tuesday.
    test('an activity is only mentioned on its days', () {
      final yoga = activity(form: 'Yoga', days: [1, 4]);
      final reminders = plan(
          activities: [yoga],
          settings: _none.copyWith(unfinishedActivity: true));
      expect(reminders.map((r) => r.at.weekday), [4, 1]);
      expect(reminders.first.category, ReminderCategory.fitness);
    });

    test('so is a dose', () {
      final base = supplement(
          frequency: SupplementModel.customDays,
          weekdays: [3, 5],
          createdAt: now);
      final wanted = SupplementModel.fromMap(
          's', {...base.toMap(), 'reminderBefore': true, 'isMedication': true});
      final reminders = plan(supplements: [wanted]);
      expect(reminders.map((r) => r.at),
          [DateTime(2026, 7, 29, 7, 50), DateTime(2026, 7, 31, 7, 50)]);
      expect(reminders.first.category, ReminderCategory.medication);
      expect(reminders.first.body, 'Time for your medication at 8:00 AM.');
    });
  });

  group('hydration', () {
    // Reminders at 8, 12, 16 and 20 o'clock, 500 ml each.
    List<PlannedReminder> water(HydrationPlan plan, int drunk,
            {DateTime? at}) =>
        ReminderPlanner(
          activities: const [],
          supplements: const [],
          sessions: const [],
          openGoals: const [],
          hydration: plan,
          waterTodayMl: drunk,
          settings: _none,
          now: at ?? now,
          daysAhead: 2,
        ).plan();
    const usual = HydrationPlan(intervalMinutes: 240);
    Iterable<int> hours(List<PlannedReminder> reminders, int day) =>
        reminders.where((r) => r.at.day == day).map((r) => r.at.hour);

    test('reminds through the day', () {
      final reminders = water(usual, 0);
      expect(hours(reminders, 28), [8, 12, 16, 20]);
      expect(hours(reminders, 29), [8, 12, 16, 20]);
      expect(reminders.first.category, ReminderCategory.hydration);
    });

    test('skips what the user is ahead of, today only', () {
      final reminders = water(usual, 1000);
      expect(hours(reminders, 28), [16, 20]);
      expect(hours(reminders, 29), [8, 12, 16, 20]);
      expect(reminders.first.body, startsWith('1000 of 2000 ml so far.'));
      expect(hours(water(usual, 2000), 28), isEmpty);
    });

    test('keeps to its days, and can be turned off', () {
      const wednesdays = HydrationPlan(intervalMinutes: 240, days: [3]);
      expect(water(wednesdays, 0).every((r) => r.at.day == 29), isTrue);
      expect(water(const HydrationPlan(hasReminders: false), 0), isEmpty);
    });
  });
}
