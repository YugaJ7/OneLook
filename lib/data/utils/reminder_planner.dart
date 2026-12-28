import 'package:onelook/data/models/activity_model.dart';
import 'package:onelook/data/models/activity_session.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/data/models/hydration_plan.dart';
import 'package:onelook/data/models/notification_settings.dart';
import 'package:onelook/data/models/planned_reminder.dart';
import 'package:onelook/data/models/supplement_model.dart';
import 'package:onelook/data/utils/dose_schedule.dart';
import 'package:onelook/data/utils/progress.dart';
import 'package:onelook/data/utils/time_parser.dart';

/// Plans the notifications of the coming days from the user's own schedule.
/// Opening the app plans them again, so two weeks ahead is enough.
class ReminderPlanner {
  final List<ActivityModel> activities;
  final List<SupplementModel> supplements;
  final List<ActivitySession> sessions;

  /// Goals that aren't reached yet.
  final List<Goal> openGoals;

  /// Goals reached in their current period. They open again in the next one.
  final List<Goal> reachedGoals;
  final HydrationPlan? hydration;
  final int waterTodayMl;
  final NotificationSettings settings;
  final DateTime now;
  final int daysAhead;
  final int maxReminders;

  const ReminderPlanner({
    required this.activities,
    required this.supplements,
    required this.sessions,
    required this.openGoals,
    this.reachedGoals = const [],
    this.hydration,
    this.waterTodayMl = 0,
    required this.settings,
    required this.now,
    this.daysAhead = 14,
    this.maxReminders = 200,
  });

  /// iOS keeps at most 64 pending notifications.
  static const maxOnIos = 50;

  /// How early the reminder before a scheduled time comes.
  static const minutesBefore = 10;
  static const _minutesAfter = 30;
  static const _progressTimes = [9 * 60, 15 * 60];
  static const _goalMorning = 10 * 60;
  static const _goalEvening = 19 * 60;
  static const _unfinishedTime = 20 * 60;
  static const _dailyReportTime = 21 * 60;
  static const _monthlyReportTime = 9 * 60 + 30;

  List<PlannedReminder> plan() {
    if (!settings.isEnabled) return const [];
    // Yesterday's late reminders may still be due just after midnight.
    final reminders = [
      for (int i = -1; i < daysAhead; i++)
        ..._planDay(DateTime(now.year, now.month, now.day + i)),
    ].where((r) => r.at.isAfter(now)).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    return _limit(reminders);
  }

  /// Keeps the soonest. Half of the places go to medication first, so that
  /// frequent reminders to drink don't push it out.
  List<PlannedReminder> _limit(List<PlannedReminder> reminders) {
    if (reminders.length <= maxReminders) return reminders;
    final doses = reminders
        .where((r) => r.category == ReminderCategory.medication)
        .take(maxReminders ~/ 2)
        .toSet();
    final others = reminders
        .where((r) => !doses.contains(r))
        .take(maxReminders - doses.length)
        .toSet();
    return reminders
        .where((r) => doses.contains(r) || others.contains(r))
        .take(maxReminders)
        .toList();
  }

  Iterable<PlannedReminder> _planDay(DateTime day) {
    final doses = [
      for (final supplement in supplements)
        ...dosesForDay(supplement.id, supplement, day),
    ].where((dose) => !dose.isChecked).toList();
    final open = activityProgress(activities, sessions, day)
        .where((p) => !p.isDone)
        .map((p) => p.activity)
        .toList();
    return [
      for (final dose in doses)
        ..._around(
          day,
          tryParseMinutesOfDay(dose.time),
          hasBefore: dose.reminderBefore ?? false,
          hasAfter: dose.reminderAfter ?? false,
          category: ReminderCategory.medication,
          title: dose.name,
          before: dose.isMedication
              ? 'Time for your medication at ${dose.time}.'
              : 'Take your daily dose at ${dose.time}.',
          after: dose.isMedication
              ? "Your ${dose.time} medication isn't marked as taken yet."
              : 'Remember to take your daily dose of ${dose.name}.',
        ),
      for (final activity in open)
        ..._around(
          day,
          activity.startMinutes,
          hasBefore: activity.reminderBefore,
          hasAfter: activity.reminderAfter,
          category: ReminderCategory.fitness,
          title: activity.form,
          before: 'Starts in $minutesBefore minutes.',
          after: "Don't forget your ${activity.form.toLowerCase()} today.",
        ),
      ..._planWater(day),
      ..._planProgress(day, doses.length + open.length),
      if (settings.unfinishedActivity && open.isNotEmpty)
        _at(
            day,
            _unfinishedTime,
            'Unfinished activity',
            'Still open today: ${open.map((a) => a.form).toSet().join(', ')}.',
            ReminderCategory.fitness),
      ..._planReports(day),
    ];
  }

  Iterable<PlannedReminder> _around(
    DateTime day,
    int? minutes, {
    required bool hasBefore,
    required bool hasAfter,
    required ReminderCategory category,
    required String title,
    required String before,
    required String after,
  }) =>
      [
        if (minutes != null && hasBefore)
          _at(day, minutes - minutesBefore, title, before, category),
        if (minutes != null && hasAfter)
          _at(day, minutes + _minutesAfter, title, after, category),
      ];

  /// Leaves out today's reminders that the user is already ahead of.
  Iterable<PlannedReminder> _planWater(DateTime day) {
    final plan = hydration;
    if (plan == null || !plan.hasReminders) return const [];
    if (!plan.days.contains(day.weekday)) return const [];
    final isToday = isSameDay(day, now);
    return [
      for (final (index, minutes) in plan.reminderMinutes.indexed)
        if (!isToday || waterTodayMl < plan.expectedAfter(index))
          _at(
              day,
              minutes,
              'Time to drink',
              isToday && waterTodayMl > 0
                  ? '$waterTodayMl of ${plan.targetMl} ml so far. '
                      'Have another glass of water.'
                  : 'Have a glass of water. '
                      'Your goal is ${plan.targetMl} ml today.',
              ReminderCategory.hydration),
    ];
  }

  Iterable<PlannedReminder> _planProgress(DateTime day, int taskCount) {
    final goals = [
      ...openGoals,
      ...reachedGoals
          .where((g) => g.range.startOf(day).isAfter(g.range.startOf(now))),
    ];
    final morning = goals.where((g) => g.reminderBefore);
    final evening = goals.where((g) => g.reminderAfter);
    String names(Iterable<Goal> goals) => goals.map((g) => g.title).join(', ');
    return [
      if (settings.generalProgress && taskCount > 0)
        for (final time in _progressTimes)
          _at(
              day,
              time,
              'Your tasks for today',
              taskCount == 1
                  ? '1 task is waiting.'
                  : '$taskCount tasks are waiting.'),
      if (settings.dailyGoalProgress && morning.isNotEmpty)
        _at(day, _goalMorning, 'Your goals', names(morning)),
      if (settings.dailyGoalProgress && evening.isNotEmpty)
        _at(day, _goalEvening, 'How are your goals going?', names(evening)),
    ];
  }

  Iterable<PlannedReminder> _planReports(DateTime day) => [
        if (settings.dailyReports)
          _at(day, _dailyReportTime, 'Daily report',
              'See how your day went in the Progress section.'),
        if (settings.monthlyReports && day.day == 1)
          _at(day, _monthlyReportTime, 'Monthly report',
              'See how last month went in the Progress section.'),
      ];

  // Minutes may lie outside the day: 10 minutes before midnight, for example.
  static PlannedReminder _at(
          DateTime day, int minutes, String title, String body,
          [ReminderCategory category = ReminderCategory.general]) =>
      PlannedReminder(
        at: DateTime(day.year, day.month, day.day, 0, minutes),
        category: category,
        title: title,
        body: body,
      );
}
