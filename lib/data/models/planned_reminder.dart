import 'package:flutter/foundation.dart';

/// What a reminder is about. Each kind can be silenced in the phone's settings.
enum ReminderCategory { medication, hydration, fitness, general }

/// A notification that is due at a certain time.
@immutable
class PlannedReminder {
  final DateTime at;
  final ReminderCategory category;
  final String title;
  final String body;

  const PlannedReminder({
    required this.at,
    this.category = ReminderCategory.general,
    required this.title,
    required this.body,
  });

  @override
  bool operator ==(Object other) =>
      other is PlannedReminder &&
      at == other.at &&
      category == other.category &&
      title == other.title &&
      body == other.body;

  @override
  int get hashCode => Object.hash(at, category, title, body);
}

/// The first number that no scheduled reminder uses.
const reminderIdLimit = 100000;

/// Gives each reminder the same number every time it is planned. Otherwise a
/// new one could replace another that the user hasn't seen yet.
Map<int, PlannedReminder> numberReminders(List<PlannedReminder> reminders) {
  final numbered = <int, PlannedReminder>{};
  for (final reminder in reminders) {
    int id = _hashOf(reminder);
    while (numbered.containsKey(id)) {
      id = (id + 1) % reminderIdLimit;
    }
    numbered[id] = reminder;
  }
  return numbered;
}

// Object.hash differs from one start of the app to the next.
int _hashOf(PlannedReminder reminder) {
  final key = '${reminder.at.millisecondsSinceEpoch ~/ 60000} '
      '${reminder.category.name} ${reminder.title}';
  return key.codeUnits
      .fold(7, (hash, unit) => (hash * 31 + unit) % 0x3fffffff)
      .remainder(reminderIdLimit);
}
