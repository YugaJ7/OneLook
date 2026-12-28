import 'package:get/get.dart';
import 'package:onelook/controllers/save_mixin.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/models/goal.dart';

/// Adds a goal in two steps, or adjusts the target of [existing].
class GoalFormController extends GetxController with SaveMixin {
  GoalFormController({this.existing}) {
    final goal = existing;
    if (goal == null) return;
    kind.value = goal.kind;
    range.value = goal.range;
    target.value = goal.target;
  }

  final Goal? existing;
  final TrackerController _tracker = Get.find();

  bool get isEditing => existing != null;

  final kind = GoalKind.walking.obs;
  final range = GoalRange.daily.obs;
  final reminderBefore = true.obs;
  final reminderAfter = true.obs;
  final target = GoalKind.walking.defaultTarget.obs;

  /// A week or month needs a bigger target than a day, so the wheel's step
  /// grows with the period.
  int get step => kind.value.step * range.value.days;
  int get optionCount => kind.value.maxSteps;

  int get selectedIndex =>
      ((target.value / step).round() - 1).clamp(0, optionCount - 1);

  int targetAt(int index) => (index + 1) * step;

  void selectTarget(int index) => target.value = targetAt(index);

  /// Opens the second step, starting from the usual target.
  void next() {
    final duplicate = _tracker.goals
        .any((g) => g.kind == kind.value && g.range == range.value);
    if (duplicate) {
      Get.snackbar('Already added',
          'You already have this goal. Edit it from the list instead.');
      return;
    }
    target.value = kind.value.defaultTarget * range.value.days;
    Get.toNamed('/goal_target');
  }

  Future<void> submit() async {
    final goal = existing?.copyWith(target: target.value) ??
        Goal(
          kind: kind.value,
          range: range.value,
          target: target.value,
          reminderBefore: reminderBefore.value,
          reminderAfter: reminderAfter.value,
          createdAt: DateTime.now(),
        );
    if (!await save(() => _tracker.goalStore.save(goal.id, goal))) return;
    if (isEditing) return showChangesSaved();
    if (!isClosed) Get.until((route) => route.settings.name == '/goals');
    Get.snackbar('Success', 'Goal added');
  }

  Future<void> deleteGoal() async {
    if (await save(() => _tracker.goalStore.delete(existing!.id))) {
      closeForm('Goal deleted');
    }
  }
}
