import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/progress/progress_controller.dart';
import 'package:onelook/controllers/save_mixin.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/models/health_reading.dart';
import 'package:onelook/data/utils/number_label.dart';

class LogReadingController extends GetxController with SaveMixin {
  static const _minDiastolic = 30.0;
  static const _maxDiastolic = 150.0;

  final HealthMetric metric;
  final TrackerController _tracker = Get.find();

  LogReadingController(this.metric);

  final primaryController = TextEditingController();
  final secondaryController = TextEditingController();

  final primaryError = RxnString();
  final secondaryError = RxnString();

  /// Used for [HealthMetric.ecg] only.
  final isEcgNormal = true.obs;

  @override
  void onClose() {
    primaryController.dispose();
    secondaryController.dispose();
    super.onClose();
  }

  void clearPrimaryError() => primaryError.value = null;
  void clearSecondaryError() => secondaryError.value = null;

  double? _parseNumber(String raw) =>
      double.tryParse(raw.trim().replaceAll(',', '.'));

  Future<void> submit() async {
    primaryError.value = null;
    secondaryError.value = null;
    final reading = switch (metric) {
      HealthMetric.ecg => _reading(isEcgNormal.value
          ? HealthReading.ecgNormal
          : HealthReading.ecgIrregular),
      HealthMetric.bloodPressure => _readBloodPressure(),
      _ => _readSingleValue(),
    };
    if (reading == null) return;
    if (await save(() => _tracker.readingStore.save('', reading))) {
      // Show the week that the new reading is in.
      if (Get.isRegistered<ProgressController>()) {
        Get.find<ProgressController>().showCurrentWeek();
      }
      closeForm('Reading saved');
    }
  }

  HealthReading _reading(double value, [double? second]) => HealthReading(
        metric: metric,
        value: value,
        secondValue: second,
        takenAt: DateTime.now(),
      );

  HealthReading? _readSingleValue() {
    final value = _parseNumber(primaryController.text);
    if (value != null && metric.accepts(value)) return _reading(value);
    primaryError.value = 'Enter a value $_allowedRange.';
    return null;
  }

  HealthReading? _readBloodPressure() {
    final systolic = _parseNumber(primaryController.text);
    final diastolic = _parseNumber(secondaryController.text);
    if (systolic == null || !metric.accepts(systolic)) {
      primaryError.value = 'Enter a systolic value $_allowedRange.';
    }
    if (diastolic == null ||
        diastolic < _minDiastolic ||
        diastolic > _maxDiastolic) {
      secondaryError.value = 'Enter a diastolic value between '
          '${formatNumber(_minDiastolic)} and ${formatNumber(_maxDiastolic)}.';
    } else if (systolic != null && diastolic >= systolic) {
      secondaryError.value = 'Diastolic must be lower than systolic.';
    }
    final hasError = primaryError.value != null || secondaryError.value != null;
    return hasError ? null : _reading(systolic!, diastolic);
  }

  String get _allowedRange =>
      'between ${formatNumber(metric.min)} and ${formatNumber(metric.max)}';
}
