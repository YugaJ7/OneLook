import 'package:onelook/data/models/activity_session.dart';
import 'package:onelook/data/models/daily_total.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/utils/health_week.dart';
import 'package:onelook/data/utils/number_label.dart';
import 'package:onelook/data/utils/progress.dart';
import 'package:onelook/data/utils/total_week.dart';

enum InsightTone { good, neutral, notice }

/// One finding about a week, in plain words.
class HealthInsight {
  final InsightTone tone;
  final String title;
  final String text;

  const HealthInsight(this.tone, this.title, this.text);
}

const _dayNames = [
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];

/// Compares a week of health and fitness data with the week before and with
/// common recommendations. Everything is worked out on the phone.
class HealthAnalysis {
  final Map<HealthTotal, TotalWeek> totals;
  final Map<HealthTotal, TotalWeek> previousTotals;
  final List<HealthWeek> vitals;
  final List<HealthWeek> previousVitals;

  /// The exercises done in the app this week.
  final List<ActivitySession> sessions;

  /// Null when the user has no hydration plan.
  final int? waterTargetMl;

  const HealthAnalysis({
    required this.totals,
    required this.previousTotals,
    this.vitals = const [],
    this.previousVitals = const [],
    this.sessions = const [],
    this.waterTargetMl,
  });

  /// WHO, "Guidelines on physical activity and sedentary behaviour" (2020).
  static const activeMinutesPerWeek = 150;

  /// AASM and Sleep Research Society consensus for adults (2015).
  static const _minSleep = 7 * 60;
  static const _irregularSleep = 3 * 60;

  /// From here on an activity counts as moderate; breathing and yoga don't.
  static const _moderateMet = 3;

  /// The lower value of a blood pressure, in mmHg.
  static const _usualDiastolic = (60, 80);
  static const _highDiastolic = 90;

  /// Smaller changes are normal from one week to the next.
  static const _notableChange = .1;
  static const _notableHeartRateChange = 5;
  static const _daysToCompare = 3;

  List<HealthInsight> get insights => [
        _steps(),
        _sleep(),
        _exercise(),
        _energy(),
        _water(),
        _heartRateChange(),
        for (final week in vitals) _outsideRange(week),
      ].nonNulls.toList();

  HealthInsight? _steps() {
    final week = totals[HealthTotal.steps];
    final average = week?.average;
    if (week == null || average == null) return null;
    final previous = previousTotals[HealthTotal.steps];
    final change = previous == null ? null : week.changeFrom(previous);
    final best = week.best!;
    final steps = formatThousands(average.round());
    final bestDay = 'Your best day was ${_dayNames[best.index]} with '
        '${formatThousands(best.value.round())}.';
    if (change == null || change.abs() < _notableChange) {
      return HealthInsight(InsightTone.neutral, '$steps steps a day', bestDay);
    }
    final percent = (change.abs() * 100).round();
    final before = formatThousands(previous!.average!.round());
    return HealthInsight(
      change > 0 ? InsightTone.good : InsightTone.notice,
      '$percent% ${change > 0 ? 'more' : 'fewer'} steps than the week before',
      '$steps a day instead of $before. $bestDay',
    );
  }

  HealthInsight? _sleep() {
    final week = totals[HealthTotal.sleep];
    final average = week?.average;
    if (week == null || average == null) return null;
    final isShort = average < _minSleep;
    final sleep = formatDuration(Duration(minutes: average.round()));
    return HealthInsight(
      isShort ? InsightTone.notice : InsightTone.good,
      '$sleep of sleep a night',
      [
        isShort
            ? 'Most adults need at least 7 hours.'
            : 'That is in line with the 7 hours or more that adults need.',
        if (week.spread >= _irregularSleep)
          'Your nights differed by up to '
              '${formatDuration(Duration(minutes: week.spread.round()))}. '
              'Regular bedtimes can help.',
      ].join(' '),
    );
  }

  HealthInsight? _exercise() {
    final exercises = sessions.where((s) => s.kind.met >= _moderateMet);
    if (exercises.isEmpty) return null;
    final minutes = exercises
        .fold(Duration.zero, (sum, session) => sum + session.elapsed)
        .inMinutes;
    final isEnough = minutes >= activeMinutesPerWeek;
    return HealthInsight(
      isEnough ? InsightTone.good : InsightTone.neutral,
      '$minutes active minutes',
      isEnough
          ? 'You reached the $activeMinutesPerWeek minutes a week that the '
              'WHO recommends.'
          : '${activeMinutesPerWeek - minutes} more to reach the '
              '$activeMinutesPerWeek minutes a week that the WHO recommends.',
    );
  }

  HealthInsight? _energy() {
    final distance = totals[HealthTotal.distance]?.sum ?? 0;
    final calories = totals[HealthTotal.calories]?.sum ?? 0;
    final parts = [
      if (distance > 0) 'covered ${distance.toStringAsFixed(1)} km',
      if (calories > 0) 'burned ${formatThousands(calories.round())} kcal',
    ];
    if (parts.isEmpty) return null;
    return HealthInsight(InsightTone.neutral, 'On the move',
        'You ${parts.join(' and ')} this week.');
  }

  HealthInsight? _water() {
    final target = waterTargetMl;
    final average = totals[HealthTotal.water]?.average;
    if (target == null || average == null) return null;
    final isEnough = average >= target;
    return HealthInsight(
      isEnough ? InsightTone.good : InsightTone.notice,
      '${formatThousands(average.round())} ml of water a day',
      isEnough
          ? 'You reached your goal of ${formatThousands(target)} ml on average.'
          : 'Your goal is ${formatThousands(target)} ml.',
    );
  }

  static int _dayCount(HealthWeek week) => week.days.nonNulls.length;

  HealthInsight? _heartRateChange() {
    HealthWeek? find(List<HealthWeek> weeks) =>
        weeks.where((w) => w.metric == HealthMetric.heartRate).firstOrNull;
    final week = find(vitals);
    final previous = find(previousVitals);
    if (week == null || previous == null) return null;
    if (_dayCount(week) < _daysToCompare ||
        _dayCount(previous) < _daysToCompare) {
      return null;
    }
    final change = (week.average! - previous.average!).round();
    if (change.abs() < _notableHeartRateChange) return null;
    return HealthInsight(
      InsightTone.neutral,
      'Heart rate ${change > 0 ? 'up' : 'down'} by ${change.abs()} BPM',
      'Your average was ${week.average!.round()} BPM, compared with '
          '${previous.average!.round()} the week before. Exercise, stress, '
          'sleep and illness all play a part.',
    );
  }

  // Watches measure heart and breath rate all day, also during exercise and
  // sleep, so the usual range at rest says nothing about them.
  static const _measuredAtRest = {
    HealthMetric.bloodPressure,
    HealthMetric.temperature,
  };

  static ReadingLevel _levelOf(HealthMetric metric, DayValue day) {
    final level = metric.levelOf(day.value);
    final diastolic = day.second;
    if (metric != HealthMetric.bloodPressure || diastolic == null) return level;
    if (diastolic > _highDiastolic) return ReadingLevel.outOfRange;
    final (low, high) = _usualDiastolic;
    final isUsual = diastolic >= low && diastolic <= high;
    return level == ReadingLevel.normal && !isUsual
        ? ReadingLevel.borderline
        : level;
  }

  static String _rangeOf(HealthMetric metric) {
    final (low, high) = metric.normal;
    final range = '${formatNumber(low)} to ${formatNumber(high)}';
    if (metric != HealthMetric.bloodPressure) return '$range ${metric.unit}';
    final (lowest, highest) = _usualDiastolic;
    return '$range over $lowest to $highest ${metric.unit}';
  }

  HealthInsight? _outsideRange(HealthWeek week) {
    final metric = week.metric;
    if (!_measuredAtRest.contains(metric)) return null;
    final levels = [
      for (final day in week.days.nonNulls) _levelOf(metric, day),
    ];
    final outside = levels.where((l) => l != ReadingLevel.normal).length;
    if (outside == 0) return null;
    final isFar = levels.contains(ReadingLevel.outOfRange);
    return HealthInsight(
      isFar ? InsightTone.notice : InsightTone.neutral,
      '${metric.title} ${isFar ? 'outside' : 'just outside'} the usual range',
      'Usual at rest is ${_rangeOf(metric)}. Your average was different on '
          '$outside of ${levels.length} ${levels.length == 1 ? 'day' : 'days'}.'
          '${isFar ? ' Talk to a doctor if this continues or you feel unwell.' : ''}',
    );
  }
}
