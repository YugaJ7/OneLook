import 'package:onelook/data/models/activity_model.dart';
import 'package:onelook/data/models/activity_session.dart';
import 'package:onelook/data/models/goal.dart';

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// How far along one of today's planned activities is.
class ActivityProgress {
  final ActivityModel activity;
  final Duration elapsed;

  const ActivityProgress(this.activity, this.elapsed);

  /// From 0 to 1. Without a planned duration, any time spent completes it.
  double get value {
    final planned = activity.plannedDuration.inSeconds;
    if (planned == 0) return elapsed > Duration.zero ? 1 : 0;
    return (elapsed.inSeconds / planned).clamp(0, 1).toDouble();
  }

  bool get isDone => value >= 1;
  bool get isStarted => elapsed > Duration.zero;

  Duration get remaining {
    final left = activity.plannedDuration - elapsed;
    return left.isNegative ? Duration.zero : left;
  }
}

/// Shares the time spent on [day] among the planned activities, in order of
/// their start, so two walks a day aren't both completed by one session.
List<ActivityProgress> activityProgress(List<ActivityModel> activities,
    List<ActivitySession> sessions, DateTime day) {
  final sorted = [...activities]
    ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
  final result = <ActivityProgress>[];
  for (final form in {for (final a in sorted) a.form}) {
    var left = sessions
        .where((s) => s.form == form && isSameDay(s.startedAt, day))
        .fold(Duration.zero, (sum, s) => sum + s.elapsed);
    final sameForm = sorted.where((a) => a.form == form).toList();
    for (final activity in sameForm) {
      final planned = activity.plannedDuration;
      final isLast = activity == sameForm.last;
      final share =
          isLast || planned == Duration.zero || left < planned ? left : planned;
      result.add(ActivityProgress(activity, share));
      left -= share;
    }
  }
  return result
    ..sort(
        (a, b) => a.activity.startMinutes.compareTo(b.activity.startMinutes));
}

class GoalProgress {
  final Goal goal;

  /// Null when the steps can't be read, because Health Connect isn't linked.
  final int? current;

  const GoalProgress(this.goal, this.current);

  double get value => ((current ?? 0) / goal.target).clamp(0, 1).toDouble();
  bool get isDone => (current ?? 0) >= goal.target;
}

GoalProgress goalProgress(Goal goal, List<ActivitySession> sessions,
    Map<GoalRange, int> steps, DateTime now) {
  if (goal.kind == GoalKind.walking) {
    return GoalProgress(goal, steps[goal.range]);
  }
  final start = goal.range.startOf(now);
  final inPeriod = sessions
      .where((s) => !s.startedAt.isBefore(start) && !s.startedAt.isAfter(now));
  final current = goal.kind == GoalKind.calories
      ? inPeriod.fold(0, (sum, s) => sum + s.calories)
      : inPeriod.fold(Duration.zero, (sum, s) => sum + s.elapsed).inMinutes;
  return GoalProgress(goal, current);
}

/// 10000 as "10 000", like in the design.
String formatThousands(int value) => value
    .toString()
    .replaceAllMapped(RegExp(r'(?<=\d)(?=(\d{3})+$)'), (_) => ' ');

/// "2h 12min", "45min" or "30s".
String formatDuration(Duration time) {
  final minutes = time.inMinutes % 60;
  if (time.inHours > 0) {
    return minutes == 0 ? '${time.inHours}h' : '${time.inHours}h ${minutes}min';
  }
  return time.inMinutes > 0 ? '${minutes}min' : '${time.inSeconds}s';
}

/// "03:12", or "1:03:12" from an hour on.
String formatClock(Duration time) {
  String pad(int n) => n.toString().padLeft(2, '0');
  final clock = '${pad(time.inMinutes % 60)}:${pad(time.inSeconds % 60)}';
  return time.inHours > 0 ? '${time.inHours}:$clock' : clock;
}
