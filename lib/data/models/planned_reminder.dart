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
