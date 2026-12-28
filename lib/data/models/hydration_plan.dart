import 'package:onelook/data/utils/parse.dart';
import 'package:onelook/data/utils/weekdays.dart';

/// How much the user wants to drink, and when to be reminded of it.
class HydrationPlan {
  /// There is one plan per user, always saved under this ID.
  static const documentId = 'plan';

  static const minTarget = 500;
  static const maxTarget = 5000;
  static const targetStep = 250;
  static const glassOptions = [150, 200, 250, 300, 500];
  static const intervalOptions = [60, 90, 120, 180, 240];

  final int targetMl;

  /// What one tap on "add" logs.
  final int glassMl;
  final bool hasReminders;

  /// The first and last possible reminder, in minutes since midnight.
  final int startMinutes;
  final int endMinutes;
  final int intervalMinutes;

  /// When to be reminded, as in [DateTime.weekday].
  final List<int> days;

  const HydrationPlan({
    this.targetMl = 2000,
    this.glassMl = 250,
    this.hasReminders = true,
    this.startMinutes = 8 * 60,
    this.endMinutes = 20 * 60,
    this.intervalMinutes = 120,
    this.days = allWeekdays,
  });

  factory HydrationPlan.fromMap(String id, Map<String, dynamic> data) {
    const usual = HydrationPlan();
    final start = readInt(data['startMinutes'], usual.startMinutes);
    final end = readInt(data['endMinutes'], usual.endMinutes);
    final isValid = start >= 0 && start < end && end < 24 * 60;
    return HydrationPlan(
      targetMl:
          readInt(data['targetMl'], usual.targetMl).clamp(minTarget, maxTarget),
      glassMl: readInt(data['glassMl'], usual.glassMl).clamp(50, 1000),
      hasReminders: readBool(data['hasReminders'], true),
      startMinutes: isValid ? start : usual.startMinutes,
      endMinutes: isValid ? end : usual.endMinutes,
      intervalMinutes: readInt(data['intervalMinutes'], usual.intervalMinutes)
          .clamp(intervalOptions.first, intervalOptions.last),
      days: readWeekdays(data['days']),
    );
  }

  /// When reminders are due on a day, in minutes since midnight.
  List<int> get reminderMinutes => [
        for (int m = startMinutes; m <= endMinutes; m += intervalMinutes) m,
      ];

  /// How much should have been drunk by the end of reminder [index].
  int expectedAfter(int index) =>
      (targetMl * (index + 1) / reminderMinutes.length).round();

  Map<String, dynamic> toMap() => {
        'targetMl': targetMl,
        'glassMl': glassMl,
        'hasReminders': hasReminders,
        'startMinutes': startMinutes,
        'endMinutes': endMinutes,
        'intervalMinutes': intervalMinutes,
        'days': days,
      };
}
