import 'package:get/get.dart';
import 'package:onelook/controllers/progress/log_reading_controller.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/screens/progress/health_analysis.dart';
import 'package:onelook/screens/progress/health_details.dart';
import 'package:onelook/screens/progress/log_reading.dart';

HealthMetric _metricArg() {
  final arg = Get.arguments;
  return arg is HealthMetric ? arg : HealthMetric.breathRate;
}

/// Details and reading-entry routes for the Progress tab.
final List<GetPage> progressRoutes = [
  GetPage(
    name: '/health_analysis',
    page: () => const HealthAnalysisScreen(),
  ),
  GetPage(
    name: '/health_details',
    page: () => HealthDetailsScreen(metric: _metricArg()),
  ),
  GetPage(
    name: '/log_reading',
    page: () => LogReadingScreen(),
    binding: BindingsBuilder(
      () => Get.put<LogReadingController>(LogReadingController(_metricArg())),
    ),
  ),
];
