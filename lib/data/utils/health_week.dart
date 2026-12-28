import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/models/health_reading.dart';

/// The average of one day's readings.
typedef DayValue = ({double value, double? second});

/// One metric over a week from Sunday to Saturday. A day without readings is
/// null, so charts can show the gap instead of inventing a value.
class HealthWeek {
  final HealthMetric metric;
  final DateTime start;
  final List<DayValue?> days;

  const HealthWeek(this.metric, this.start, this.days);

  factory HealthWeek.from(
      HealthMetric metric, List<HealthReading> readings, DateTime start) {
    return HealthWeek(metric, start, [
      for (int i = 0; i < 7; i++)
        _average(
            metric,
            readings.where((r) =>
                r.metric == metric &&
                r.takenAt.year == _day(start, i).year &&
                r.takenAt.month == _day(start, i).month &&
                r.takenAt.day == _day(start, i).day)),
    ]);
  }

  static DateTime _day(DateTime start, int i) =>
      DateTime(start.year, start.month, start.day + i);

  static DayValue? _average(HealthMetric metric, Iterable<HealthReading> day) {
    if (day.isEmpty) return null;
    // One irregular ECG makes the day irregular; averaging would hide it.
    if (metric == HealthMetric.ecg) {
      final isIrregular = day.any((r) => r.value != HealthReading.ecgNormal);
      return (value: isIrregular ? 1 : 0, second: null);
    }
    final seconds = day.map((r) => r.secondValue).whereType<double>();
    return (
      value: day.fold(0.0, (sum, r) => sum + r.value) / day.length,
      second: seconds.isEmpty
          ? null
          : seconds.reduce((a, b) => a + b) / seconds.length,
    );
  }

  bool get isEmpty => days.every((d) => d == null);

  double? get average {
    final values = days.map((d) => d?.value).whereType<double>();
    if (values.isEmpty) return null;
    return values.reduce((a, b) => a + b) / values.length;
  }
}
