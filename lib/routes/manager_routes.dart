import 'package:get/get.dart';
import 'package:onelook/controllers/home/add_activity.dart';
import 'package:onelook/controllers/home/add_supplement.dart';
import 'package:onelook/controllers/manager/goal_form_controller.dart';
import 'package:onelook/data/models/activity_model.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/data/models/supplement_model.dart';
import 'package:onelook/screens/home/add_activity.dart';
import 'package:onelook/screens/home/add_supplement.dart';
import 'package:onelook/screens/manager/activities.dart';
import 'package:onelook/screens/manager/changes_saved.dart';
import 'package:onelook/screens/manager/goal_form.dart';
import 'package:onelook/screens/manager/goals.dart';
import 'package:onelook/screens/manager/supplements.dart';

T? _argument<T>() {
  final argument = Get.arguments;
  return argument is T ? argument : null;
}

/// Lists and forms for activities, supplements and goals. A form edits the
/// item passed as its argument, or adds a new one.
final List<GetPage> managerRoutes = [
  GetPage(name: '/activities', page: () => const ActivitiesScreen()),
  GetPage(name: '/supplements', page: () => const SupplementsScreen()),
  GetPage(name: '/goals', page: () => const GoalsScreen()),
  GetPage(name: '/changes_saved', page: () => const ChangesSavedScreen()),
  GetPage(
    name: '/add_activity',
    page: () => AddActivityScreen(),
    binding: BindingsBuilder(
        () => Get.put<AddActivityController>(AddActivityController(
              existing: _argument<ActivityModel>(),
              initialForm: _argument<String>(),
            ))),
  ),
  GetPage(
    name: '/add_supplement',
    page: () => AddSupplementScreen(),
    binding: BindingsBuilder(() => Get.put<AddSupplementController>(
        AddSupplementController(existing: _argument<SupplementModel>()))),
  ),
  GetPage(
    name: '/add_goal',
    page: () => AddGoalScreen(),
    binding: BindingsBuilder(
        () => Get.put<GoalFormController>(GoalFormController())),
  ),
  GetPage(name: '/goal_target', page: () => GoalTargetScreen()),
  GetPage(
    name: '/edit_goal',
    page: () => GoalTargetScreen(),
    binding: BindingsBuilder(() => Get.put<GoalFormController>(
        GoalFormController(existing: _argument<Goal>()))),
  ),
];
