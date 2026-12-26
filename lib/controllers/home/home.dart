import 'dart:developer';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/user_controller.dart';
import 'package:onelook/data/models/today_dose_item.dart';
import 'package:onelook/data/repository/supplement_repository.dart';
import 'package:onelook/data/utils/dose_schedule.dart';

class HomeScreenController extends GetxController {
  HomeScreenController({SupplementRepository? repository})
      : _repository = repository ?? SupplementRepository();

  final SupplementRepository _repository;
  final UserController userController = Get.find<UserController>();
  final RxList<TodayDoseItem> todayDoses = <TodayDoseItem>[].obs;

  late final AppLifecycleListener _lifecycleListener;

  @override
  void onInit() {
    super.onInit();
    // The day may have changed while the app was in the background.
    _lifecycleListener = AppLifecycleListener(onResume: refreshDoses);
    refreshDoses();
  }

  @override
  void onClose() {
    _lifecycleListener.dispose();
    super.onClose();
  }

  Future<void> refreshDoses() async {
    try {
      final supplements = await _repository.getActiveSupplements();
      final now = DateTime.now();
      todayDoses.assignAll([
        for (final entry in supplements)
          ...dosesForDay(entry['docId'], entry['supplement'], now),
      ]..sort(compareDoses));
    } catch (e) {
      log("Failed to load doses: $e");
      Get.snackbar("Error", "Couldn't load your supplements.");
    }
  }

  Future<void> toggleDoseCheck({
    required String docId,
    required int dayIndex,
    required int doseIndex,
  }) async {
    final index = _indexOf(docId, dayIndex, doseIndex);
    if (index < 0) return;
    final isChecked = !todayDoses[index].isChecked;

    // Show the change right away; offline, the write isn't confirmed until
    // the device reconnects.
    _setChecked(docId, dayIndex, doseIndex, isChecked);
    try {
      await _repository.updateTracking(
          docId, dayIndex, "dose_$doseIndex", isChecked);
    } catch (e) {
      log("Failed to update dose: $e");
      _setChecked(docId, dayIndex, doseIndex, !isChecked);
      Get.snackbar("Error", "Couldn't update this dose. Please try again.");
    }
  }

  int _indexOf(String docId, int dayIndex, int doseIndex) =>
      todayDoses.indexWhere((item) =>
          item.docId == docId &&
          item.dayIndex == dayIndex &&
          item.doseIndex == doseIndex);

  void _setChecked(String docId, int dayIndex, int doseIndex, bool isChecked) {
    final index = _indexOf(docId, dayIndex, doseIndex);
    if (index < 0) return;
    todayDoses.assignAll([
      for (int i = 0; i < todayDoses.length; i++)
        i == index
            ? todayDoses[i].copyWith(isChecked: isChecked)
            : todayDoses[i],
    ]..sort(compareDoses));
  }
}
