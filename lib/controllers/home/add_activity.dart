import 'package:get/get.dart';
import 'package:onelook/data/models/activity_model.dart';
import 'package:onelook/data/repository/activity_repository.dart';
import 'package:onelook/data/repository/auth_repository.dart';
import 'package:onelook/data/utils/firestore_write.dart';
import 'package:onelook/data/utils/time_formatter.dart';

class AddActivityController extends GetxController {
  AddActivityController({ActivityRepository? repository})
      : _repo = repository ?? ActivityRepository();

  final ActivityRepository _repo;

  final isSaving = false.obs;

  final isReminderBeforeTimeChecked = false.obs;
  final isReminderAfterTimeChecked = false.obs;

  final selectedFormIndex = (-1).obs;
  final selectedTimeOption = ''.obs;
  final isCustomTimeSelected = false.obs;

  final customHour = 0.obs;
  final customMinute = 0.obs;

  final durationHour = 0.obs;
  final durationMinute = 0.obs;

  final activity = [
    {"icon": "running", "label": "Running"},
    {"icon": "walking", "label": "Walking"},
    {"icon": "biking", "label": "Cycling"},
    {"icon": "fitness", "label": "Fitness"},
    {"icon": "yoga", "label": "Yoga"},
    {"icon": "exercise", "label": "Exercise"},
    {"icon": "rollers", "label": "Rollers"},
    {"icon": "breath", "label": "Breathing"},
    {"icon": "kcal", "label": "Spa"},
  ];

  final timesOfDay = [
    {"icon": "sunrise", "label": "Morning"},
    {"icon": "afternoon", "label": "Afternoon"},
    {"icon": "sunset", "label": "Evening"},
    {"icon": "night", "label": "Night"},
  ];

  String get customTimeFormatted {
    final h = customHour.value.toString().padLeft(2, '0');
    final m = customMinute.value.toString().padLeft(2, '0');
    return "$h:$m";
  }

  String get customTimeDisplay =>
      TimeFormatter.toAmPm(customHour.value, customMinute.value);

  void setCustomTime(int hour, int minute) {
    customHour.value = hour;
    customMinute.value = minute;
    isCustomTimeSelected.value = true;
    selectedTimeOption.value = "Custom";
  }

  void submitActivity() async {
    if (isSaving.value) return;

    if (selectedFormIndex.value < 0 || selectedTimeOption.value.isEmpty) {
      Get.snackbar("Error", "Please select an activity and time.");
      return;
    }

    final activitydata = ActivityModel(
      form: activity[selectedFormIndex.value]["label"]!,
      timeOfDay: selectedTimeOption.value,
      customTime: customTimeFormatted,
      duration: "${durationHour.value}h ${durationMinute.value}m",
      reminderBefore: isReminderBeforeTimeChecked.value,
      reminderAfter: isReminderAfterTimeChecked.value,
      createdAt: DateTime.now(),
    );

    isSaving.value = true;
    try {
      final userId = Get.find<AuthRepository>().currentUserId;
      if (userId != null) {
        final isSynced =
            await confirmWrite(_repo.addActivity(userId, activitydata));
        // closeOverlays: Get.back() would only dismiss an open snackbar.
        if (!isClosed) Get.back(closeOverlays: true);
        Get.snackbar(
            "Success",
            isSynced
                ? "Activity added successfully"
                : "Activity saved on this device. It will sync when you're online.");
      } else {
        Get.snackbar("Error", "User not authenticated");
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to save activity: $e");
    } finally {
      isSaving.value = false;
    }
  }
}
