import 'dart:async';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:onelook/controllers/settings/notification_settings_controller.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/data/models/planned_reminder.dart';
import 'package:onelook/data/services/notification_service.dart';
import 'package:onelook/data/utils/progress.dart';
import 'package:onelook/data/utils/reminder_planner.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the phone's reminders in step with the user's data and settings.
class ReminderController extends GetxController {
  ReminderController(this._service);

  static const _announcedKey = 'announced_goals';
  static const _delay = Duration(seconds: 2);

  final NotificationService _service;
  final TrackerController _tracker = Get.find();
  final NotificationSettingsController _settings = Get.find();

  Timer? _pending;
  Worker? _worker;
  bool _hasAsked = false;

  // Runs never overlap: the last one must win.
  Future<void> _lastRun = Future.value();

  @override
  void onInit() {
    super.onInit();
    _worker = everAll([
      _tracker.activities,
      _tracker.supplements,
      _tracker.sessions,
      _tracker.goals,
      _tracker.steps,
      _tracker.isActive,
      _settings.settings,
    ], (_) => _planSoon());
  }

  @override
  void onClose() {
    _pending?.cancel();
    _worker?.dispose();
    super.onClose();
  }

  /// Removes everything this user was or would be reminded of.
  Future<void> clear() {
    _pending?.cancel();
    return _lastRun = _lastRun.then((_) => _clear());
  }

  Future<void> _clear() async {
    try {
      await _service.cancelAll();
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(_announcedKey);
    } catch (e) {
      log('Clearing reminders failed: $e');
    }
  }

  // Several lists change at once when the data loads.
  void _planSoon() {
    _pending?.cancel();
    _pending = Timer(_delay, () => _lastRun = _lastRun.then((_) => _update()));
  }

  Future<void> _update() async {
    try {
      if (!_tracker.isActive.value) return await _service.schedule(const []);
      // Planning with half of the data would drop reminders.
      if (_tracker.isLoading || _tracker.loadError.value) return;
      if (_settings.settings.value.isEnabled && !_hasAsked) {
        _hasAsked = true;
        await _service.requestPermission();
      }
      await _service.schedule(_plan());
      await _announceGoals();
    } catch (e) {
      log('Planning reminders failed: $e');
    }
  }

  List<GoalProgress> get _goals => _tracker.goalProgressList;

  List<PlannedReminder> _plan() => ReminderPlanner(
        activities: _tracker.activities,
        supplements: _tracker.supplements,
        sessions: _tracker.sessions,
        openGoals: [
          for (final progress in _goals)
            if (!progress.isDone) progress.goal
        ],
        reachedGoals: [
          for (final progress in _goals)
            if (progress.isDone) progress.goal
        ],
        settings: _settings.settings.value,
        now: DateTime.now(),
      ).plan();

  /// Tells about each goal once per period.
  Future<void> _announceGoals() async {
    final settings = _settings.settings.value;
    if (!settings.isEnabled || !settings.goalCompletion) return;
    final preferences = await SharedPreferences.getInstance();
    final announced = preferences.getStringList(_announcedKey) ?? const [];
    final reached = {
      for (final progress in _goals)
        if (progress.isDone) _keyOf(progress.goal): progress.goal
    };
    // Goals of past periods are dropped here. One that was announced stays,
    // even when its progress can't be read for a moment.
    final current = {for (final progress in _goals) _keyOf(progress.goal)};
    await preferences.setStringList(_announcedKey, [
      ...{...announced.where(current.contains), ...reached.keys}
    ]);
    for (final MapEntry(:key, :value) in reached.entries) {
      if (announced.contains(key)) continue;
      await _service.show('Goal achieved', 'You reached your ${value.title}.');
    }
  }

  String _keyOf(Goal goal) {
    final start = goal.range.startOf(_tracker.now.value);
    return '${goal.id}:${goal.target}:${start.toIso8601String()}';
  }
}
