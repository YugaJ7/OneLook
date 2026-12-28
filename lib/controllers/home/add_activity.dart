import 'package:get/get.dart';
import 'package:onelook/controllers/save_mixin.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/models/activity_kind.dart';
import 'package:onelook/data/models/activity_model.dart';
import 'package:onelook/data/utils/time_formatter.dart';
import 'package:onelook/data/utils/weekdays.dart';

/// Adds an activity, or edits [existing].
class AddActivityController extends GetxController with SaveMixin {
  AddActivityController({this.existing, String? initialForm}) {
    final activity = existing;
    if (activity == null) {
      selectedForm.value = initialForm ?? '';
      return;
    }
    selectedForm.value = activity.form;
    selectedTimeOption.value = activity.timeOfDay;
    isReminderBeforeTimeChecked.value = activity.reminderBefore;
    isReminderAfterTimeChecked.value = activity.reminderAfter;
    duration.value = activity.plannedDuration;
    days.value = activity.days;
    if (isCustomTimeSelected) customMinutes.value = activity.startMinutes;
  }

  final ActivityModel? existing;
  final _store = Get.find<TrackerController>().activityStore;

  bool get isEditing => existing != null;

  final isReminderBeforeTimeChecked = true.obs;
  final isReminderAfterTimeChecked = true.obs;
  final selectedForm = ''.obs;
  final selectedTimeOption = ''.obs;
  final customMinutes = 0.obs;
  final duration = const Duration(minutes: 30).obs;
  final days = Rx<List<int>>(allWeekdays);

  ActivityKind get kind => ActivityKind.of(selectedForm.value);

  bool get isCustomTimeSelected =>
      selectedTimeOption.value == ActivityModel.customTimeOption;

  /// What the custom time button shows, or null when a preset is selected.
  String? get customTimeLabel => isCustomTimeSelected
      ? TimeFormatter.toAmPm(
          customMinutes.value ~/ 60, customMinutes.value % 60)
      : null;

  void setCustomTime(int hour, int minute) {
    customMinutes.value = hour * 60 + minute;
    selectedTimeOption.value = ActivityModel.customTimeOption;
  }

  ActivityModel _build() {
    String pad(int n) => n.toString().padLeft(2, '0');
    final time = duration.value;
    return ActivityModel(
      form: selectedForm.value,
      timeOfDay: selectedTimeOption.value,
      customTime:
          '${pad(customMinutes.value ~/ 60)}:${pad(customMinutes.value % 60)}',
      duration: '${time.inHours}h ${time.inMinutes % 60}m',
      days: days.value,
      reminderBefore: isReminderBeforeTimeChecked.value,
      reminderAfter: isReminderAfterTimeChecked.value,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );
  }

  Future<void> submitActivity() async {
    if (selectedForm.value.isEmpty || selectedTimeOption.value.isEmpty) {
      Get.snackbar('Missing Info', 'Please select an activity and time.');
      return;
    }
    if (duration.value == Duration.zero) {
      Get.snackbar('Missing Info', 'Please choose how long it takes.');
      return;
    }
    if (!await save(() => _store.save(existing?.id ?? '', _build()))) return;
    isEditing ? showChangesSaved() : closeForm('Activity added successfully');
  }

  Future<void> deleteActivity() async {
    if (await save(() => _store.delete(existing!.id))) {
      closeForm('Activity deleted');
    }
  }
}
