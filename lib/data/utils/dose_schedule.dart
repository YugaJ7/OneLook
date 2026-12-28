import 'package:onelook/data/models/supplement_model.dart';
import 'package:onelook/data/models/today_dose_item.dart';
import 'package:onelook/data/utils/time_parser.dart';

/// Whole calendar days from [from] to [to]. Uses UTC so that a 23-hour
/// daylight-saving day still counts as one day.
int calendarDaysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;

bool _isScheduled(SupplementModel supplement, DateTime day, int dayIndex) {
  final isWeekend =
      day.weekday == DateTime.saturday || day.weekday == DateTime.sunday;
  switch (supplement.frequency) {
    case 'Weekdays':
      return !isWeekend;
    case 'Weekends':
      return isWeekend;
    case 'Every other day':
      return dayIndex.isEven;
    case SupplementModel.customDays:
      return supplement.days.contains(day.weekday);
    default:
      return true;
  }
}

/// The doses of [supplement] due on [day]; empty when none are scheduled.
List<TodayDoseItem> dosesForDay(
    String docId, SupplementModel supplement, DateTime day) {
  final dayIndex = calendarDaysBetween(supplement.createdAt, day);
  // endDate carries a time of day, so a finished supplement can still be
  // returned as active for part of the day after its last tracked one.
  if (dayIndex < 0 || dayIndex >= supplement.tracking.length) return [];
  if (!_isScheduled(supplement, day, dayIndex)) return [];

  final tracking = supplement.tracking[dayIndex];
  return [
    for (int i = 0; i < supplement.timeOfDay.length; i++)
      TodayDoseItem(
        docId: docId,
        name: supplement.name,
        form: supplement.form,
        isMedication: supplement.isMedication,
        meal: supplement.meal,
        amount: supplement.dosageAmount,
        reminderBefore: supplement.reminderBefore,
        reminderAfter: supplement.reminderAfter,
        doseIndex: i,
        time: supplement.timeOfDay[i],
        isChecked: tracking['dose_$i'] ?? false,
        dayIndex: dayIndex,
      ),
  ];
}

/// Unchecked doses first, then by time (unreadable times last), then by name.
int compareDoses(TodayDoseItem a, TodayDoseItem b) {
  if (a.isChecked != b.isChecked) return a.isChecked ? 1 : -1;

  const endOfDay = 24 * 60;
  final timeA = tryParseMinutesOfDay(a.time) ?? endOfDay;
  final timeB = tryParseMinutesOfDay(b.time) ?? endOfDay;
  return timeA != timeB ? timeA.compareTo(timeB) : a.name.compareTo(b.name);
}
