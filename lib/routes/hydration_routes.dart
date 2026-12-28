import 'package:get/get.dart';
import 'package:onelook/controllers/hydration/hydration_controller.dart';
import 'package:onelook/controllers/hydration/hydration_plan_controller.dart';
import 'package:onelook/screens/hydration/hydration.dart';
import 'package:onelook/screens/hydration/hydration_plan.dart';

/// Hydration tracking and plan setup routes.
final List<GetPage> hydrationRoutes = [
  GetPage(
    name: '/hydration',
    page: () => HydrationScreen(),
    binding: BindingsBuilder(() {
      if (!Get.isRegistered<HydrationController>()) {
        Get.put<HydrationController>(HydrationController());
      }
    }),
  ),
  GetPage(
    name: '/hydration_plan',
    page: () => HydrationPlanScreen(),
    binding: BindingsBuilder(
        () => Get.put<HydrationPlanController>(HydrationPlanController())),
  ),
];
