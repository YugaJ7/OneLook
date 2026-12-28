import 'package:get/get.dart';
import 'package:onelook/controllers/activity/timer_controller.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/screens/activity/activity_result.dart';
import 'package:onelook/screens/activity/timer.dart';
import 'package:onelook/screens/activity/watch.dart';

/// Running an activity, its result, and linking a watch.
final List<GetPage> activityRoutes = [
  GetPage(
    name: '/timer',
    page: () => TimerScreen(),
    popGesture: false,
    binding: BindingsBuilder(() {
      Get.put<TimerController>(TimerController(Get.arguments as String));
    }),
  ),
  GetPage(
    name: '/activity_result',
    page: () => ActivityResultScreen(result: Get.arguments as SessionResult),
  ),
  GetPage(
    name: '/goal_achieved',
    page: () => GoalAchievedScreen(goal: Get.arguments as Goal),
  ),
  GetPage(name: '/watch', page: () => const WatchScreen()),
  GetPage(name: '/watch_help', page: () => const WatchHelpScreen()),
];
