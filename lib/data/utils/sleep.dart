import 'package:onelook/data/models/daily_total.dart';

typedef TimeSpan = ({DateTime from, DateTime to});

/// Who is up for longer than this starts a new night, or a nap.
const _longestBreak = Duration(hours: 2);

/// Sleep per day, without the time that [awake] covers. A phone and a watch may
/// report the same night, so time that is covered twice counts once. A night
/// belongs to the day it ends on.
List<DailyTotal> sleepPerDay(List<TimeSpan> asleep,
    {List<TimeSpan> awake = const []}) {
  final breaks = _merge(awake);
  final minutes = <DateTime, double>{};
  for (final night in _nights(_merge(asleep))) {
    final end = night.last.to;
    final day = DateTime(end.year, end.month, end.day);
    final slept = night.fold(0, (sum, span) => sum + _slept(span, breaks));
    minutes[day] = (minutes[day] ?? 0) + slept;
  }
  return [
    for (final MapEntry(key: day, :value) in minutes.entries)
      if (value > 0) DailyTotal(HealthTotal.sleep, day, value),
  ];
}

int _slept(TimeSpan span, List<TimeSpan> breaks) =>
    span.to.difference(span.from).inMinutes -
    breaks.fold(0, (sum, b) => sum + _overlap(span, b));

int _overlap(TimeSpan a, TimeSpan b) {
  final from = a.from.isAfter(b.from) ? a.from : b.from;
  final to = a.to.isBefore(b.to) ? a.to : b.to;
  return to.isAfter(from) ? to.difference(from).inMinutes : 0;
}

List<List<TimeSpan>> _nights(List<TimeSpan> sorted) =>
    sorted.fold([], (nights, span) {
      final last = nights.lastOrNull;
      if (last == null || span.from.difference(last.last.to) > _longestBreak) {
        return [
          ...nights,
          [span]
        ];
      }
      return [
        ...nights.take(nights.length - 1),
        [...last, span]
      ];
    });

List<TimeSpan> _merge(List<TimeSpan> spans) {
  final sorted = spans.where((s) => s.to.isAfter(s.from)).toList()
    ..sort((a, b) => a.from.compareTo(b.from));
  final merged = <TimeSpan>[];
  for (final span in sorted) {
    final last = merged.lastOrNull;
    if (last == null || span.from.isAfter(last.to)) {
      merged.add(span);
    } else if (span.to.isAfter(last.to)) {
      merged.last = (from: last.from, to: span.to);
    }
  }
  return merged;
}
