import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onelook/components/navbar/navbar.dart';
import 'package:onelook/controllers/auth/login_controller.dart';
import 'package:onelook/controllers/auth/onboarding_controller.dart';
import 'package:onelook/controllers/auth/sign_up_controller.dart';
import 'package:onelook/controllers/home/home.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';
import 'package:onelook/controllers/notifications/inbox_controller.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/controllers/user_controller.dart';
import 'package:onelook/data/models/daily_total.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/models/hydration_plan.dart';
import 'package:onelook/data/models/water_intake.dart';
import 'package:onelook/data/repository/auth_repository.dart';
import 'package:onelook/data/services/health_source.dart';
import 'package:onelook/routes/account_routes.dart';
import 'package:onelook/routes/activity_routes.dart';
import 'package:onelook/routes/hydration_routes.dart';
import 'package:onelook/routes/manager_routes.dart';
import 'package:onelook/routes/progress_routes.dart';
import 'package:onelook/routes/settings_routes.dart';
import 'package:onelook/screens/auth/login.dart';
import 'package:onelook/screens/auth/onboarding.dart';
import 'package:onelook/screens/auth/sign_up.dart';

import '../support/fakes.dart';

typedef Phone = ({String name, Size size, double top, double bottom});

/// A layout that doesn't fit reports an overflow, which fails the test.
void main() {
  const phones = <Phone>[
    (name: 'a small phone', size: Size(320, 568), top: 20, bottom: 0),
    (name: 'a 3-button phone', size: Size(360, 640), top: 24, bottom: 48),
    (name: 'a phone with a notch', size: Size(393, 852), top: 59, bottom: 34),
    (name: 'a large phone', size: Size(430, 932), top: 59, bottom: 34),
  ];
  final forms = <String, Object?>{
    '/login': null,
    '/signup': null,
    '/edit_name': null,
    '/edit_email': null,
    '/change_password': null,
    '/add_supplement': null,
    '/log_reading': HealthMetric.bloodPressure,
    '/hydration_plan': null,
  };
  final screens = <String, Object?>{
    ...forms,
    '/onboarding': null,
    '/personal_data': null,
    '/password_changed': null,
    '/activities': null,
    '/supplements': null,
    '/goals': null,
    '/add_activity': activity(),
    '/add_goal': null,
    '/edit_goal': goal(),
    '/changes_saved': null,
    '/health_details': HealthMetric.bloodPressure,
    '/health_analysis': null,
    '/hydration': null,
    '/watch': null,
    '/watch_help': null,
    '/activity_manager': null,
    '/contact_us': null,
    '/notification_settings': null,
    '/notification_settings/todo': null,
  };

  setUp(setUpTestApp);
  tearDown(Get.reset);

  Future<void> pumpApp(WidgetTester tester, Phone phone,
      {double textScale = 1}) async {
    final insets = FakeViewPadding(top: phone.top, bottom: phone.bottom);
    useScreenSize(tester, phone.size);
    tester.view
      ..padding = insets
      ..viewPadding = insets;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    final stores = FakeStores();
    stores.activities.put('a', activity());
    stores.supplements.put('s', supplement());
    stores.goals.put('g', goal());
    stores.hydration.put(HydrationPlan.documentId, const HydrationPlan());
    stores.water.put('w', WaterIntake(amountMl: 1250, takenAt: DateTime.now()));
    stores.health.state = HealthLink.linked;
    stores.health.hasFullAccess = false;
    stores.health.totals = [
      for (final kind in HealthTotal.values)
        for (int i = 0; i < 14; i++)
          DailyTotal(kind, DateUtils.addDaysToDate(DateTime.now(), -i), 12345),
    ];
    Get.put<AuthRepository>(FakeAuthRepository(), permanent: true);
    Get.put<UserController>(FakeUserController(), permanent: true);
    Get.put(stores.tracker(), permanent: true).start();
    addTearDown(() => Get.find<TrackerController>().stop());
    Get.put(InboxController(), permanent: true);
    Get.put(NavbarController(), permanent: true);
    Get.put(HomeScreenController(), permanent: true);
    await tester.pumpWidget(GetMaterialApp(
      initialRoute: '/navbar',
      getPages: [
        GetPage(name: '/navbar', page: () => Navbar()),
        GetPage(
            name: '/onboarding',
            page: () => OnboardingScreen(),
            binding: BindingsBuilder(
                () => Get.put<OnboardingController>(OnboardingController()))),
        GetPage(
            name: '/login',
            page: () => LoginScreen(),
            binding: BindingsBuilder(
                () => Get.put<LoginController>(LoginController()))),
        GetPage(
            name: '/signup',
            page: () => SignUpScreen(),
            binding: BindingsBuilder(
                () => Get.put<SignUpController>(SignUpController()))),
        ...accountRoutes,
        ...activityRoutes,
        ...hydrationRoutes,
        ...managerRoutes,
        ...progressRoutes,
        ...settingsRoutes,
      ],
    ));
    await tester.pumpAndSettle();
  }

  Future<void> visit(
      WidgetTester tester, Map<String, Object?> screens, String reason) async {
    for (final MapEntry(key: route, value: arguments) in screens.entries) {
      Get.toNamed(route, arguments: arguments);
      await tester.pumpAndSettle();
      expect(Get.currentRoute, route);
      expect(tester.takeException(), isNull, reason: '$route $reason');
      Get.back();
      await tester.pumpAndSettle();
    }
  }

  for (final phone in phones) {
    testWidgets('every screen fits on ${phone.name}', (tester) async {
      await pumpApp(tester, phone);
      for (int tab = 0; tab < 4; tab++) {
        Get.find<NavbarController>().changeIndex(tab);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'tab $tab');
      }
      await visit(tester, screens, 'on ${phone.name}');
    });

    testWidgets('forms fit above the keyboard on ${phone.name}',
        (tester) async {
      await pumpApp(tester, phone);
      tester.view.viewInsets = const FakeViewPadding(bottom: 270);
      await visit(tester, forms, 'with the keyboard open');
    });
  }

  testWidgets('every screen fits with large text', (tester) async {
    await pumpApp(tester, phones[1], textScale: 1.5);
    await visit(tester, screens, 'with large text');
  });
}
