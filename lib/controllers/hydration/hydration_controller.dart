import 'dart:developer';

import 'package:get/get.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/models/water_intake.dart';
import 'package:onelook/data/utils/firestore_write.dart';

/// Logs and removes today's water drinks.
class HydrationController extends GetxController {
  HydrationController({DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final TrackerController tracker = Get.find();
  final DateTime Function() _clock;

  Future<void> addGlass() async {
    final plan = tracker.hydrationPlan;
    if (plan == null) return;
    await add(plan.glassMl);
  }

  Future<void> add(int ml) async {
    if (ml <= 0) return;
    final intake = WaterIntake(amountMl: ml, takenAt: _clock());
    try {
      await confirmWrite(tracker.waterStore.save('', intake));
    } catch (e) {
      log('Failed to log water: $e');
      Get.snackbar('Error', "Couldn't save your changes. Please try again.");
    }
  }

  Future<void> remove(WaterIntake intake) async {
    if (intake.id.isEmpty) return;
    try {
      await confirmWrite(tracker.waterStore.delete(intake.id));
    } catch (e) {
      log('Failed to delete water: $e');
      Get.snackbar('Error', "Couldn't save your changes. Please try again.");
    }
  }
}
