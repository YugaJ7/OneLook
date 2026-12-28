import 'package:flutter_test/flutter_test.dart';
import 'package:onelook/data/models/activity_model.dart';
import 'package:onelook/data/models/activity_session.dart';
import 'package:onelook/data/models/goal.dart';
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
  }) =>
      ReminderPlanner(
        activities: activities,
        supplements: supplements,
        sessions: sessions,
        openGoals: goals,
        settings: settings,
        now: at ?? now,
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
    expect(reminders, hasLength(ReminderPlanner.maxReminders));
    expect(reminders.first.at, DateTime(2026, 7, 28, 9, 50));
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
    ).plan().map((r) => r.at);
    expect(times.first, DateTime(2026, 7, 29, 10));
    expect(times, hasLength(6));
  });
}
