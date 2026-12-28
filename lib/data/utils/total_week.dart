import 'dart:math';

import 'package:onelook/data/models/daily_total.dart';
import 'package:onelook/data/utils/progress.dart';

/// One total over a week from Sunday to Saturday. A day without data is null.
class TotalWeek {
  final HealthTotal kind;
  final DateTime start;
  final List<double?> days;

  /// The day that isn't over yet, when it is in this week.
  final int? todayIndex;

  const TotalWeek(this.kind, this.start, this.days, {this.todayIndex});

  factory TotalWeek.from(
      HealthTotal kind, List<DailyTotal> totals, DateTime start, DateTime now) {
    final dates = [
      for (int i = 0; i < 7; i++)
        DateTime(start.year, start.month, start.day + i),
    ];
    final today = dates.indexWhere((day) => isSameDay(day, now));
    return TotalWeek(
      kind,
      start,
      [for (final day in dates) _sumOf(kind, totals, day)],
      todayIndex: today < 0 ? null : today,
    );
  }

  static double? _sumOf(
      HealthTotal kind, List<DailyTotal> totals, DateTime day) {
    final values = totals
        .where((t) => t.kind == kind && isSameDay(t.day, day) && t.value > 0)
        .map((t) => t.value);
    return values.isEmpty ? null : values.reduce((a, b) => a + b);
  }

  bool get isEmpty => days.every((d) => d == null);
  double get sum => days.fold(0, (sum, d) => sum + (d ?? 0));

  // Today's steps would pull the average down until the evening. The night
  // before today is complete.
  List<double> get _finished {
    final all = days.whereType<double>().toList();
    if (kind == HealthTotal.sleep || todayIndex == null) return all;
    final finished = [
      for (final (i, day) in days.indexed)
        if (i != todayIndex && day != null) day,
    ];
    return finished.isEmpty ? all : finished;
  }

  int get finishedDayCount => _finished.length;

  /// Per day that has data.
  double? get average {
    final values = _finished;
    return values.isEmpty
        ? null
        : values.reduce((a, b) => a + b) / values.length;
  }

  /// The day with the highest value.
  ({int index, double value})? get best {
    if (isEmpty) return null;
    final value = days.whereType<double>().reduce(max);
    return (index: days.indexOf(value), value: value);
  }

  /// The difference between the highest and lowest day.
  double get spread {
    final values = _finished;
    return values.isEmpty ? 0 : values.reduce(max) - values.reduce(min);
  }

  static const _daysToCompare = 3;

  /// How the average changed, .1 for 10% more. Null when either week has too
  /// few days to say.
  double? changeFrom(TotalWeek previous) {
    final now = average;
    final before = previous.average;
    if (now == null || before == null || before == 0) return null;
    if (finishedDayCount < _daysToCompare ||
        previous.finishedDayCount < _daysToCompare) {
      return null;
    }
    return now / before - 1;
  }
}
