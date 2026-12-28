import 'dart:developer';

import 'package:get/get.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/utils/inbox.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The notifications the user hasn't deleted yet.
class InboxController extends GetxController {
  static const _key = 'dismissed_notifications';
  static const _maxRemembered = 200;

  final TrackerController _tracker = Get.find();
  final _dismissed = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      _dismissed.assignAll(preferences.getStringList(_key) ?? const []);
    } catch (e) {
      log('Loading deleted notifications failed: $e');
    }
  }

  bool get _hasLastWeekData {
    final week = GoalRange.weekly.startOf(_tracker.now.value);
    final last = DateTime(week.year, week.month, week.day - 7);
    return HealthMetric.values
        .any((metric) => !_tracker.healthWeek(metric, last).isEmpty);
  }

  List<InboxItem> get items => buildInbox(
        goals: _tracker.goalProgressList,
        doses: _tracker.todayDoses,
        activities: _tracker.todayActivities,
        hydration: _tracker.hydration,
        hasLastWeekData: _hasLastWeekData,
        now: _tracker.now.value,
      ).where((item) => !_dismissed.contains(item.id)).toList();

  /// Forgets what this user deleted.
  Future<void> clear() async {
    _dismissed.clear();
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(_key);
    } catch (e) {
      log('Clearing deleted notifications failed: $e');
    }
  }

  Future<void> dismiss(InboxItem item) async {
    final all = [..._dismissed, item.id];
    _dismissed.assignAll(all
        .skip(all.length > _maxRemembered ? all.length - _maxRemembered : 0));
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setStringList(_key, _dismissed.toList());
    } catch (e) {
      log('Saving deleted notifications failed: $e');
    }
  }
}
