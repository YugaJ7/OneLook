import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/widgets/dialog/duration_dialog.dart';
import 'package:onelook/controllers/save_mixin.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/models/supplement_model.dart';
import 'package:onelook/data/utils/time_formatter.dart';
import 'package:onelook/data/utils/weekdays.dart';

/// Adds a supplement, or edits [existing].
class AddSupplementController extends GetxController with SaveMixin {
  AddSupplementController({this.existing});

  final SupplementModel? existing;
  final _store = Get.find<TrackerController>().supplementStore;
  final textController = TextEditingController();

  bool get isEditing => existing != null;

  // Supplement Info
  final isMedication = false.obs;
  final selectedFormIndex = 0.obs;
  final selectedDosageTimes = 1.obs;
  final selectedDosageAmount = 1.obs;
  final days = Rx<List<int>>(allWeekdays);

  // Dropdown Selections
  final selectedFrequency = ''.obs;
  final selectedDuration = ''.obs;

  // Meal Option
  final selectedMealOption = ''.obs;

  // Reminder Toggles
  final isReminderBeforeTimeChecked = true.obs;
  final isReminderAfterTimeChecked = true.obs;

  /// What each time of day is saved as.
  static const presetTimes = {
    'Morning': '8:00 AM',
    'Afternoon': '12:00 PM',
    'Evening': '4:00 PM',
    'Night': '8:00 PM',
  };

  final selectedTimeOptions = <RxString>[].obs;

  // Supplement Forms
  final supplementForms = [
    'pill',
    'tablet',
    'sachet',
    'drops',
    'spoon',
  ];

  final frequencyOptions = [
    'Everyday',
    'Weekdays',
    'Every other day',
    'Weekends',
    SupplementModel.customDays,
  ];

  final durationOptions = [
    '3 days',
    '7 days',
    '14 days',
    '30 days',
    '60 days',
    '90 days',
    'Custom...'
  ];

  final mealOptions = [
    "Before meal",
    "After meal",
    "During meal",
    "No meal",
  ];

  /// The time of dose [index] when it isn't one of [presetTimes].
  String? customTimeLabel(int index) {
    final time = selectedTimeOptions[index].value;
    return time.isEmpty || presetTimes.containsValue(time) ? null : time;
  }

  @override
  void onInit() {
    super.onInit();
    selectedFrequency.value = frequencyOptions[0];
    selectedDuration.value = '30 days';
    selectedMealOption.value = 'Before meal';
    _initializeSelections(1); // Default: 1 dosage time
    if (existing != null) _load(existing!);
  }

  void _load(SupplementModel supplement) {
    textController.text = supplement.name;
    isMedication.value = supplement.isMedication;
    final form = supplementForms.indexOf(supplement.form);
    selectedFormIndex.value = form < 0 ? 0 : form;
    selectedDosageTimes.value = supplement.timeOfDay.length;
    selectedDosageAmount.value = supplement.dosageAmount;
    selectedFrequency.value = supplement.frequency;
    days.value = supplement.days;
    selectedDuration.value = _daysLabel(supplement.duration);
    // An older name of the same choice.
    selectedMealOption.value =
        supplement.meal == 'With meal' ? 'During meal' : supplement.meal;
    isReminderBeforeTimeChecked.value = supplement.reminderBefore;
    isReminderAfterTimeChecked.value = supplement.reminderAfter;
    selectedTimeOptions.value = [for (final t in supplement.timeOfDay) t.obs];
  }

  static String _daysLabel(int days) => days == 1 ? '1 day' : '$days days';

  void _initializeSelections(int count) {
    final kept = selectedTimeOptions.take(count).toList();
    selectedTimeOptions.value = [
      ...kept,
      for (int i = kept.length; i < count; i++) ''.obs,
    ];
  }

  /// Handles preset time slot selection
  void setPresetTime(int index, String label) {
    selectedTimeOptions[index].value = label;
  }

  /// Handles custom time selection
  void setCustomTime(int index, int hour, int minute) {
    final label = TimeFormatter.toAmPm(hour, minute);
    selectedTimeOptions[index].value = label;
  }

  /// Handles dosage times update (when user taps selector)
  void updateDosageCount(int count) {
    selectedDosageTimes.value = count;
    _initializeSelections(count);
  }

  /// Handles 'Custom...' duration input
  Future<void> updateDuration(BuildContext context, String value) async {
    if (value != 'Custom...') {
      selectedDuration.value = value;
      return;
    }
    // Dismissing the dialog keeps the previous duration.
    final days = await showDialog<int>(
      context: context,
      builder: (_) => const CustomDurationDialog(),
    );
    if (days != null) {
      selectedDuration.value = _daysLabel(days);
    }
  }

  int _parseDuration(String value) {
    final regex = RegExp(r'\d+');
    final match = regex.firstMatch(value);
    if (match != null) {
      return int.tryParse(match.group(0) ?? '') ?? 30;
    }
    return 30;
  }

  Future<void> submitSupplement() async {
    final name = textController.text.trim();
    if (name.isEmpty || selectedTimeOptions.any((rx) => rx.value.isEmpty)) {
      Get.snackbar("Missing Info", "Please fill all required fields.");
      return;
    }
    if (!await save(() => _store.save(existing?.id ?? '', _build(name)))) {
      return;
    }
    isEditing ? showChangesSaved() : closeForm('Supplement added');
  }

  SupplementModel _build(String name) {
    final durationDays = _parseDuration(selectedDuration.value);
    final createdAt = existing?.createdAt ?? DateTime.now();
    return SupplementModel(
      name: name,
      form: supplementForms[selectedFormIndex.value],
      isMedication: isMedication.value,
      dosageAmount: selectedDosageAmount.value,
      dosageTimes: selectedDosageTimes.value,
      frequency: selectedFrequency.value,
      days: days.value,
      duration: durationDays,
      meal: selectedMealOption.value,
      timeOfDay: [for (final rx in selectedTimeOptions) rx.value],
      reminderBefore: isReminderBeforeTimeChecked.value,
      reminderAfter: isReminderAfterTimeChecked.value,
      tracking: SupplementModel.buildTracking(
          durationDays, selectedDosageTimes.value, _latestTracking()),
      createdAt: createdAt,
      endDate: createdAt.add(Duration(days: durationDays)),
    );
  }

  // Doses may have been checked, here or on another phone, since the form was
  // opened.
  List<Map<String, bool>> _latestTracking() {
    if (existing == null) return const [];
    return Get.find<TrackerController>()
        .supplements
        .firstWhere((s) => s.id == existing!.id, orElse: () => existing!)
        .tracking;
  }

  Future<void> deleteSupplement() async {
    if (await save(() => _store.delete(existing!.id))) {
      closeForm('Supplement deleted');
    }
  }

  @override
  void onClose() {
    textController.dispose();
    super.onClose();
  }
}
