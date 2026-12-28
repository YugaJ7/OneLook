import 'package:onelook/data/models/goal.dart';
import 'package:onelook/data/models/today_dose_item.dart';
import 'package:onelook/data/utils/progress.dart';
import 'package:onelook/data/utils/reminder_planner.dart';
import 'package:onelook/data/utils/time_parser.dart';

enum InboxKind { goal, dose, water, report, activity }

class InboxItem {
  /// Changes with the day or week, so tomorrow's reminder is a new one.
  final String id;
  final InboxKind kind;
  final String text;

  const InboxItem({required this.id, required this.kind, required this.text});
}

/// Everything worth telling the user right now.
List<InboxItem> buildInbox({
  required List<GoalProgress> goals,
  required List<TodayDoseItem> doses,
  required List<ActivityProgress> activities,
  HydrationProgress? hydration,
  required bool hasLastWeekData,
  required DateTime now,
}) {
  final minutes = now.hour * 60 + now.minute;
  final week = GoalRange.weekly.startOf(now);
  String day(DateTime d) => '${d.year}-${d.month}-${d.day}';
  return [
    for (final progress in goals)
      if (progress.isDone)
        InboxItem(
          id: 'goal:${progress.goal.id}:${day(progress.goal.range.startOf(now))}',
          kind: InboxKind.goal,
          text: 'You have achieved your ${progress.goal.title}',
        ),
    for (final dose in doses)
      if (!dose.isChecked && _inboxStart(dose) <= minutes)
        InboxItem(
          id: 'dose:${dose.docId}:${dose.dayIndex}:${dose.doseIndex}',
          kind: InboxKind.dose,
          text: 'Remember to take your daily dose of ${dose.name}',
        ),
    if (hydration != null && hydration.isBehind(now))
      InboxItem(
        id: 'water:${day(now)}',
        kind: InboxKind.water,
        text: 'Drink some water. ${hydration.remainingMl} ml left for today',
      ),
    if (hasLastWeekData)
      InboxItem(
        id: 'week:${day(week)}',
        kind: InboxKind.report,
        text: 'New Weekly Report is available in Progress section',
      ),
    for (final progress in activities)
      if (progress.isStarted && !progress.isDone)
        InboxItem(
          id: 'activity:${progress.activity.id}:${day(now)}',
          kind: InboxKind.activity,
          text: 'Finish your ${progress.activity.form}. Just '
              '${100 - (progress.value * 100).floor()}% left for today',
        ),
  ];
}

// With its first reminder, which opens the inbox when tapped.
int _inboxStart(TodayDoseItem dose) {
  final due = tryParseMinutesOfDay(dose.time) ?? 0;
  return dose.reminderBefore == true
      ? due - ReminderPlanner.minutesBefore
      : due;
}
