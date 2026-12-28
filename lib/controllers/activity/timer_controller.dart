import 'dart:async';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/save_mixin.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/models/activity_kind.dart';
import 'package:onelook/data/models/activity_session.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/utils/progress.dart';

/// What the result screen shows after an activity.
class SessionResult {
  final ActivitySession session;

  /// False when part of the planned time is left.
  final bool isComplete;

  /// Daily goals that this session completed.
  final List<Goal> achieved;

  const SessionResult(this.session,
      {required this.isComplete, this.achieved = const []});
}

/// Times one activity. The time is taken from the clock, so it stays right
/// while the app is in the background.
class TimerController extends GetxController with SaveMixin {
  TimerController(this.form, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  static const _defaultTraining = Duration(minutes: 5);
  static const skipStep = Duration(seconds: 10);
  static const _breathIn = 4;
  static const _breathCycle = 10;

  final String form;
  final DateTime Function() _clock;
  final TrackerController _tracker = Get.find();

  late final DateTime _startedAt;
  late final Set<String> _openGoalIds;

  /// Time spent on this activity earlier today, which this session continues.
  late final Duration alreadyDone;

  /// The planned time. Zero when there is none.
  late final Duration total;

  late final Rx<Duration> position;
  final isRunning = true.obs;
  final isSoundOn = true.obs;

  /// From the moment the user stops until the result shows.
  final isFinishing = false.obs;

  Timer? _ticker;
  late DateTime _resumedAt;
  late Duration _positionAtResume;

  ActivityKind get kind => ActivityKind.of(form);
  bool get isBreathing => kind.isBreathing;
  String get title => isBreathing ? 'Breath Training' : form;
  bool get isBreathingIn => position.value.inSeconds % _breathCycle < _breathIn;

  Duration get _spent => position.value - alreadyDone;
  bool get _isComplete => position.value >= total;

  @override
  void onInit() {
    super.onInit();
    final planned = _tracker.todayActivities
        .where((p) => p.activity.form == form && !p.isDone)
        .firstOrNull;
    alreadyDone = planned?.elapsed ?? Duration.zero;
    final plannedTime = planned?.activity.plannedDuration ?? Duration.zero;
    total = plannedTime == Duration.zero && isBreathing
        ? _defaultTraining
        : plannedTime;
    _startedAt = _clock();
    _openGoalIds = {
      for (final progress in _tracker.goalProgressList)
        if (!progress.isDone) progress.goal.id,
    };
    position = alreadyDone.obs;
    _resume();
  }

  @override
  void onClose() {
    _ticker?.cancel();
    super.onClose();
  }

  void _resume() {
    _resumedAt = _clock();
    _positionAtResume = position.value;
    isRunning.value = true;
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) => _tick());
  }

  void _pause() {
    _tick();
    _ticker?.cancel();
    isRunning.value = false;
  }

  void togglePlay() {
    if (isFinishing.value) return;
    isRunning.value ? _pause() : _resume();
  }

  void toggleSound() => isSoundOn.toggle();

  void _tick() {
    if (!isRunning.value) return;
    final wasBreathingIn = isBreathingIn;
    final next = _positionAtResume + _clock().difference(_resumedAt);
    position.value = isBreathing && next > total ? total : next;
    if (isBreathing && isSoundOn.value && wasBreathingIn != isBreathingIn) {
      SystemSound.play(SystemSoundType.click);
      HapticFeedback.lightImpact();
    }
    if (isBreathing && _isComplete) finish();
  }

  /// Moves within the training. Time saved earlier can't be taken back.
  void seek(Duration to) {
    position.value = to < alreadyDone
        ? alreadyDone
        : to > total
            ? total
            : to;
    _resumedAt = _clock();
    _positionAtResume = position.value;
  }

  void skip(Duration by) => seek(position.value + by);

  /// Saves the time spent and shows the result, or just leaves when no time
  /// was spent.
  Future<void> finish() async {
    if (isFinishing.value) return;
    isFinishing.value = true;
    try {
      await _finish();
    } finally {
      isFinishing.value = false;
    }
  }

  Future<void> _finish() async {
    if (isRunning.value) {
      _ticker?.cancel();
      if (!(isBreathing && _isComplete)) {
        position.value = _positionAtResume + _clock().difference(_resumedAt);
      }
      isRunning.value = false;
    }
    if (_spent.inSeconds < 1) {
      Get.back(closeOverlays: true);
      return;
    }
    final session = await _buildSession();
    final achieved = await _achievedBy(session);
    if (!await save(() => _tracker.sessionStore.save('', session))) return;
    unawaited(_tracker.refreshHealth());
    if (isClosed) return;
    Get.offNamed('/activity_result',
        arguments: SessionResult(session,
            isComplete: _isComplete, achieved: achieved));
  }

  Future<ActivitySession> _buildSession() async {
    final readings = _tracker.readings
        .where((r) => r.metric == HealthMetric.breathRate)
        .where((r) => isSameDay(r.takenAt, _startedAt))
        .toList()
      ..sort((a, b) => a.takenAt.compareTo(b.takenAt));
    final isLinked = _tracker.steps.isNotEmpty;
    return ActivitySession(
      form: form,
      startedAt: _startedAt,
      elapsed: _spent,
      steps: isLinked && !isBreathing
          ? await _tracker.health.steps(_startedAt, _clock())
          : null,
      calories: kind.estimateCalories(_spent),
      breathRateBefore: isBreathing
          ? readings
              .where((r) => !r.takenAt.isAfter(_startedAt))
              .lastOrNull
              ?.value
          : null,
      breathRateAfter: isBreathing
          ? readings
              .where((r) => r.takenAt.isAfter(_startedAt))
              .lastOrNull
              ?.value
          : null,
    );
  }

  /// The daily goals that were open when the activity started and aren't now.
  Future<List<Goal>> _achievedBy(ActivitySession session) async {
    final now = _clock();
    // The known count may or may not include this activity, so read it again.
    final stepsToday = _tracker.steps.isEmpty
        ? null
        : await _tracker.health.steps(GoalRange.daily.startOf(now), now);
    final steps = {
      ..._tracker.steps,
      if (stepsToday != null) GoalRange.daily: stepsToday,
    };
    final sessions = [..._tracker.sessions, session];
    return [
      for (final goal in _tracker.goals)
        if (goal.range == GoalRange.daily &&
            _openGoalIds.contains(goal.id) &&
            goalProgress(goal, sessions, steps, now,
                    measured: _tracker.measuredTotals)
                .isDone)
          goal,
    ];
  }
}
