import 'dart:developer';

import 'package:get/get.dart';
import 'package:onelook/controllers/notifications/inbox_controller.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/controllers/user_controller.dart';
import 'package:onelook/data/models/today_dose_item.dart';
import 'package:onelook/data/utils/dose_schedule.dart';

class HomeScreenController extends GetxController {
  final TrackerController tracker = Get.find();
  final InboxController inbox = Get.find();
  final UserController userController = Get.find<UserController>();

  // Taps show right away: offline, saving takes until the phone reconnects.
  final _unsaved = <(String, int, int), bool>{}.obs;

  List<TodayDoseItem> get todayDoses => [
        for (final dose in tracker.todayDoses)
          dose.copyWith(isChecked: _unsaved[_keyOf(dose)] ?? dose.isChecked),
      ]..sort(compareDoses);

  static (String, int, int) _keyOf(TodayDoseItem dose) =>
      (dose.docId, dose.dayIndex, dose.doseIndex);

  Future<void> toggleDoseCheck(TodayDoseItem dose) async {
    final key = _keyOf(dose);
    final isChecked = !dose.isChecked;
    _unsaved[key] = isChecked;
    try {
      await tracker.supplementStore.updateTracking(
          dose.docId, dose.dayIndex, 'dose_${dose.doseIndex}', isChecked);
    } catch (e) {
      log("Failed to update dose: $e");
      Get.snackbar("Error", "Couldn't update this dose. Please try again.");
    } finally {
      // Unless it was tapped again in the meantime.
      if (_unsaved[key] == isChecked) _unsaved.remove(key);
    }
  }
}
