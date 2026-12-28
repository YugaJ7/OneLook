import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onelook/components/form/weekday_field.dart';
import 'package:onelook/controllers/home/home.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';
import 'package:onelook/controllers/hydration/hydration_plan_controller.dart';
import 'package:onelook/controllers/notifications/inbox_controller.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/controllers/user_controller.dart';
import 'package:onelook/data/models/hydration_plan.dart';
import 'package:onelook/data/models/water_intake.dart';
import 'package:onelook/data/repository/auth_repository.dart';
import 'package:onelook/routes/hydration_routes.dart';
import 'package:onelook/screens/home/home.dart';

import '../support/fakes.dart';

void main() {
  late FakeStores stores;

  setUp(() {
    setUpTestApp();
    stores = FakeStores();
    Get.put<AuthRepository>(FakeAuthRepository(), permanent: true);
    Get.put<UserController>(FakeUserController(), permanent: true);
  });
  tearDown(Get.reset);

  Future<void> open(WidgetTester tester, String route,
      {Size size = const Size(400, 1200), double textScale = 1}) async {
    useScreenSize(tester, size);
    Get.put(NavbarController());
    Get.put(stores.tracker()).start();
    addTearDown(() => Get.find<TrackerController>().stop());
    Get.put(InboxController());
    Get.put(HomeScreenController());
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: GetMaterialApp(
          initialRoute: '/home',
          getPages: [
            GetPage(
                name: '/home',
                page: () => route == '/home'
                    ? HomeScreen()
                    : const Scaffold(body: Text('HOME'))),
            ...hydrationRoutes,
          ],
        ),
      ),
    );
    if (route != '/home') {
      Get.toNamed(route);
      await tester.pumpAndSettle();
    } else {
      await tester.pumpAndSettle();
    }
  }

  testWidgets('sets up a hydration plan', (tester) async {
    await open(tester, '/hydration');
    expect(find.text('Set up hydration'), findsOneWidget);

    await tester.tap(find.text('Set up hydration'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('300 ml'));
    await tester.tap(find.text('3 h'));
    await tester.tap(find.text('Save plan'));
    await tester.pumpAndSettle(const Duration(seconds: 4));

    final saved = stores.hydration.docs[HydrationPlan.documentId];
    expect(saved, isNotNull);
    final plan = HydrationPlan.fromMap(HydrationPlan.documentId, saved!);
    expect(plan.glassMl, 300);
    expect(plan.intervalMinutes, 180);
  });

  testWidgets('refuses invalid times in hydration plan', (tester) async {
    await open(tester, '/hydration_plan');
    final controller = Get.find<HydrationPlanController>();
    controller.setStartTime(20, 0);
    controller.setEndTime(8, 0);
    await tester.pump();

    await tester.tap(find.text('Save plan'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Check the times'), findsOneWidget);
    expect(stores.hydration.docs, isEmpty);
    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  testWidgets('one tap adds a glass on Home and two quick taps add two',
      (tester) async {
    stores.hydration.put(
      HydrationPlan.documentId,
      const HydrationPlan(targetMl: 2000, glassMl: 250),
    );
    stores.water.delay = const Duration(seconds: 2);
    await open(tester, '/home');

    final addButton = find.byTooltip('Add 250 ml');
    expect(addButton, findsOneWidget);

    await tester.tap(addButton);
    await tester.pump(const Duration(milliseconds: 50));
    expect(stores.water.items, hasLength(1));
    expect(stores.water.items.single.amountMl, 250);

    await tester.tap(addButton);
    await tester.pump(const Duration(milliseconds: 50));
    expect(stores.water.items, hasLength(2));

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('deletes a drink on the hydration screen', (tester) async {
    stores.hydration.put(
      HydrationPlan.documentId,
      const HydrationPlan(targetMl: 2000, glassMl: 250),
    );
    stores.water.put(
      'w1',
      WaterIntake(id: 'w1', amountMl: 330, takenAt: DateTime.now()),
    );
    await open(tester, '/hydration');

    expect(find.text('330 ml'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();

    expect(stores.water.docs, isEmpty);
    expect(find.text('Nothing logged yet.'), findsOneWidget);
  });

  testWidgets('weekday field keeps the last selected day', (tester) async {
    var selected = [1];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => WeekdayField(
              selected: selected,
              onChanged: (next) => setState(() => selected = next),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('Monday'));
    await tester.pump();
    expect(selected, [1]);

    await tester.tap(find.bySemanticsLabel('Wednesday'));
    await tester.pump();
    expect(selected, [1, 3]);
  });

  for (final route in ['/hydration', '/hydration_plan']) {
    testWidgets('$route fits 320x568 with 1.5x text scale', (tester) async {
      stores.hydration.put(
        HydrationPlan.documentId,
        const HydrationPlan(targetMl: 2000, glassMl: 250),
      );
      stores.water.put(
        'w1',
        WaterIntake(id: 'w1', amountMl: 250, takenAt: DateTime.now()),
      );
      await open(
        tester,
        route,
        size: const Size(320, 568),
        textScale: 1.5,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
