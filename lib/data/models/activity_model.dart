import 'package:onelook/data/models/activity_kind.dart';
import 'package:onelook/data/utils/parse.dart';
import 'package:onelook/data/utils/weekdays.dart';

/// An activity the user plans to do on certain days of the week.
class ActivityModel {
  static const customTimeOption = 'Custom';

  /// When each time of day starts, in minutes since midnight.
  static const presetMinutes = {
    'Morning': 8 * 60,
    'Afternoon': 12 * 60,
    'Evening': 16 * 60,
    'Night': 20 * 60,
  };

  final String id;
  final String form;
  final String timeOfDay;
  final String customTime;
  final String duration;

  /// As in [DateTime.weekday].
  final List<int> days;
  final bool reminderBefore;
  final bool reminderAfter;
  final DateTime createdAt;

  const ActivityModel({
    this.id = '',
    required this.form,
    required this.timeOfDay,
    required this.customTime,
    required this.duration,
    this.days = allWeekdays,
    required this.reminderBefore,
    required this.reminderAfter,
    required this.createdAt,
  });

  factory ActivityModel.fromMap(String id, Map<String, dynamic> data) =>
      ActivityModel(
        id: id,
        form: readString(data['form'], 'Exercise'),
        timeOfDay: readString(data['timeOfDay'], 'Morning'),
        customTime: readString(data['customTime'], '00:00'),
        duration: readString(data['duration'], '0h 0m'),
        days: readWeekdays(data['days']),
        reminderBefore: readBool(data['reminderBefore']),
        reminderAfter: readBool(data['reminderAfter']),
        createdAt: readDate(data['createdAt']) ?? DateTime(2025),
      );

  static final _duration = RegExp(r'^(\d+)h (\d+)m$');
  static final _clock = RegExp(r'^(\d{1,2}):(\d{2})$');

  ActivityKind get kind => ActivityKind.of(form);

  bool isPlannedOn(DateTime day) => days.contains(day.weekday);

  Duration get plannedDuration {
    final match = _duration.firstMatch(duration);
    if (match == null) return Duration.zero;
    return Duration(
        hours: int.parse(match.group(1)!), minutes: int.parse(match.group(2)!));
  }

  /// The planned start in minutes since midnight.
  int get startMinutes {
    final match =
        timeOfDay == customTimeOption ? _clock.firstMatch(customTime) : null;
    if (match != null) {
      return int.parse(match.group(1)!) * 60 + int.parse(match.group(2)!);
    }
    return presetMinutes[timeOfDay] ?? presetMinutes['Morning']!;
  }

  Map<String, dynamic> toMap() {
    return {
      "form": form,
      "timeOfDay": timeOfDay,
      "customTime": customTime,
      "duration": duration,
      "days": days,
      "reminderBefore": reminderBefore,
      "reminderAfter": reminderAfter,
      "createdAt": createdAt.toIso8601String(),
    };
  }
}
