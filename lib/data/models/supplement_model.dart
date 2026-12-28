import 'package:onelook/data/utils/parse.dart';
import 'package:onelook/data/utils/weekdays.dart';

class SupplementModel {
  /// The [frequency] that uses [days].
  static const customDays = 'Certain days';

  final String id;
  final String name;
  final String form;

  /// Prescribed, rather than a vitamin or the like.
  final bool isMedication;
  final int dosageAmount;
  final int dosageTimes;
  final String frequency;

  /// Only for [customDays], as in [DateTime.weekday].
  final List<int> days;
  final int duration;
  final String meal;
  final List<String> timeOfDay;
  final bool reminderBefore;
  final bool reminderAfter;
  final List<Map<String, bool>> tracking;
  final DateTime createdAt;
  final DateTime endDate;

  SupplementModel({
    this.id = '',
    required this.name,
    required this.form,
    this.isMedication = false,
    required this.dosageAmount,
    required this.dosageTimes,
    required this.frequency,
    this.days = allWeekdays,
    required this.duration,
    required this.meal,
    required this.timeOfDay,
    required this.reminderBefore,
    required this.reminderAfter,
    required this.tracking,
    required this.createdAt,
    required this.endDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'form': form,
      'isMedication': isMedication,
      'dosageAmount': dosageAmount,
      'dosageTimes': dosageTimes,
      'frequency': frequency,
      'days': days,
      'duration': duration,
      'meal': meal,
      'timeOfDay': timeOfDay,
      'reminderBefore': reminderBefore,
      'reminderAfter': reminderAfter,
      'tracking': tracking,
      'createdAt': createdAt.toIso8601String(),
      'endDate': endDate.toIso8601String(),
    };
  }

  factory SupplementModel.fromMap(String id, Map<String, dynamic> data) {
    return SupplementModel(
      id: id,
      name: data['name'],
      form: data['form'],
      isMedication: readBool(data['isMedication']),
      dosageAmount: data['dosageAmount'],
      dosageTimes: data['dosageTimes'],
      frequency: data['frequency'],
      days: readWeekdays(data['days']),
      duration: data['duration'],
      meal: data['meal'],
      timeOfDay: List<String>.from(data['timeOfDay']),
      reminderBefore: data['reminderBefore'],
      reminderAfter: data['reminderAfter'],
      tracking: List<Map<String, bool>>.from(
        (data['tracking'] as List).map((e) => Map<String, bool>.from(e)),
      ),
      createdAt: DateTime.parse(data['createdAt']),
      endDate: DateTime.parse(data['endDate']),
    );
  }

  /// The tracking list for [days] days with [doses] doses each, keeping what
  /// has already been checked in [previous].
  static List<Map<String, bool>> buildTracking(int days, int doses,
          [List<Map<String, bool>> previous = const []]) =>
      [
        for (int day = 0; day < days; day++)
          {
            for (int i = 0; i < doses; i++)
              'dose_$i':
                  day < previous.length && (previous[day]['dose_$i'] ?? false),
          }
      ];
}
