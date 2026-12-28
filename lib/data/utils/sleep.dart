import 'package:onelook/data/models/daily_total.dart';

typedef TimeSpan = ({DateTime from, DateTime to});

/// Sleep per day. A phone and a watch may report the same night, so time that
/// is covered twice counts once. A night belongs to the day it ends on.
List<DailyTotal> sleepPerDay(List<TimeSpan> spans) {
  final minutes = <DateTime, double>{};
  for (final span in _merge(spans)) {
    final day = DateTime(span.to.year, span.to.month, span.to.day);
    final length = span.to.difference(span.from).inMinutes.toDouble();
    minutes[day] = (minutes[day] ?? 0) + length;
  }
  return [
    for (final MapEntry(key: day, :value) in minutes.entries)
      DailyTotal(HealthTotal.sleep, day, value),
  ];
}

List<TimeSpan> _merge(List<TimeSpan> spans) {
  final sorted = spans.where((s) => s.to.isAfter(s.from)).toList()
    ..sort((a, b) => a.from.compareTo(b.from));
  return sorted.fold(<TimeSpan>[], (merged, span) {
    final last = merged.lastOrNull;
    if (last == null || span.from.isAfter(last.to)) return [...merged, span];
    final to = span.to.isAfter(last.to) ? span.to : last.to;
    return [
      ...merged.take(merged.length - 1),
      (from: last.from, to: to),
    ];
  });
}
