import 'package:get/get.dart';
import 'package:onelook/controllers/save_mixin.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/models/hydration_plan.dart';
import 'package:onelook/data/utils/weekdays.dart';

/// Sets up or updates the user's [HydrationPlan].
class HydrationPlanController extends GetxController with SaveMixin {
  HydrationPlanController() {
    final plan = _tracker.hydrationPlan ?? const HydrationPlan();
    targetMl.value = plan.targetMl;
    glassMl.value = plan.glassMl;
    hasReminders.value = plan.hasReminders;
    startMinutes.value = plan.startMinutes;
    endMinutes.value = plan.endMinutes;
    intervalMinutes.value = plan.intervalMinutes;
    days.value = plan.days;
  }

  final TrackerController _tracker = Get.find();

  final targetMl = 2000.obs;
  final glassMl = 250.obs;
  final hasReminders = true.obs;
  final startMinutes = (8 * 60).obs;
  final endMinutes = (20 * 60).obs;
  final intervalMinutes = 120.obs;
  final days = Rx<List<int>>(allWeekdays);

  int get optionCount =>
      (HydrationPlan.maxTarget - HydrationPlan.minTarget) ~/
          HydrationPlan.targetStep +
      1;

  int targetAt(int index) =>
      HydrationPlan.minTarget + index * HydrationPlan.targetStep;

  int get selectedIndex =>
      ((targetMl.value - HydrationPlan.minTarget) ~/ HydrationPlan.targetStep)
          .clamp(0, optionCount - 1);

  void selectTarget(int index) => targetMl.value = targetAt(index);

  void setStartTime(int hour, int minute) =>
      startMinutes.value = hour * 60 + minute;

  void setEndTime(int hour, int minute) =>
      endMinutes.value = hour * 60 + minute;

  static String intervalLabel(int minutes) =>
      minutes % 60 == 0 ? '${minutes ~/ 60} h' : '${minutes / 60} h';

  Future<void> submit() async {
    final hasValidHours = endMinutes.value > startMinutes.value;
    if (hasReminders.value && !hasValidHours) {
      Get.snackbar('Check the times', 'The end must be later than the start.');
      return;
    }
    const usual = HydrationPlan();
    final plan = HydrationPlan(
      targetMl: targetMl.value,
      glassMl: glassMl.value,
      hasReminders: hasReminders.value,
      startMinutes: hasValidHours ? startMinutes.value : usual.startMinutes,
      endMinutes: hasValidHours ? endMinutes.value : usual.endMinutes,
      intervalMinutes: intervalMinutes.value,
      days: days.value,
    );
    if (!await save(
        () => _tracker.hydrationStore.save(HydrationPlan.documentId, plan))) {
      return;
    }
    closeForm('Hydration plan saved');
  }
}
