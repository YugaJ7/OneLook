import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/routes/manager_routes.dart';

import '../support/fakes.dart';

void main() {
  late FakeStores stores;

  setUp(() {
    setUpTestApp();
    stores = FakeStores();
  });
  tearDown(Get.reset);

  Future<void> open(WidgetTester tester, String route,
      {Size size = const Size(400, 1600)}) async {
    useScreenSize(tester, size);
    Get.put(NavbarController());
    Get.put(stores.tracker()).start();
    addTearDown(() => Get.find<TrackerController>().stop());
    await tester.pumpWidget(GetMaterialApp(
      initialRoute: '/navbar',
      getPages: [
        GetPage(
            name: '/navbar', page: () => const Scaffold(body: Text('TABS'))),
        ...managerRoutes,
      ],
    ));
    Get.toNamed(route);
    await tester.pumpAndSettle();
  }

  testWidgets('adds a goal in two steps', (tester) async {
    await open(tester, '/goals');
    await tester.tap(find.text('Add Goal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exercise'));
    await tester.tap(find.text('Weekly'));
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Adjust your Weekly Exercise Goal'), findsOneWidget);
    await tester.tap(find.text('Add Goal').last);
    await tester.pumpAndSettle(const Duration(seconds: 4));

    final saved = stores.goals.items.single;
    expect((saved.kind, saved.range, saved.target),
        (GoalKind.exercise, GoalRange.weekly, 210));
    expect(find.text('Your goals'), findsOneWidget);
    expect(find.text('Weekly Exercise Goal'), findsOneWidget);
  });

  testWidgets('refuses the same goal twice', (tester) async {
    stores.goals.put('g', goal());
    await open(tester, '/goals');
    await tester.tap(find.text('Add Goal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Already added'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  testWidgets('editing a goal keeps it and leads home', (tester) async {
    stores.goals.put('g', goal());
    await open(tester, '/goals');
    await tester.tap(find.text('Daily Step Goal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm changes'));
    await tester.pumpAndSettle();
    expect(stores.goals.docs.keys, ['g']);
    await tester.tap(find.text('Back to Home'));
    await tester.pumpAndSettle();
    expect(find.text('TABS'), findsOneWidget);
  });

  testWidgets('deleting an activity asks first', (tester) async {
    stores.activities.put('a', activity(form: 'Yoga'));
    await open(tester, '/activities');
    await tester.tap(find.text('Yoga').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete activity'));
    await tester.pumpAndSettle();
    expect(stores.activities.docs, hasLength(1));
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(stores.activities.docs, isEmpty);
    expect(find.text('Your activities'), findsOneWidget);
  });

  testWidgets('a suggestion opens the form with it selected', (tester) async {
    await open(tester, '/activities');
    await tester.tap(find.text('Running'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Morning'));
    await tester.tap(find.text('Add Activity').last);
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(stores.activities.items.single.form, 'Running');
  });

  for (final route in [
    '/activities',
    '/supplements',
    '/goals',
    '/add_goal',
    '/goal_target',
    '/add_activity',
    '/add_supplement',
    '/changes_saved'
  ]) {
    testWidgets('$route fits a small phone', (tester) async {
      stores.activities.put('a', activity());
      stores.supplements.put('s', supplement());
      stores.goals.put('g', goal());
      if (route == '/goal_target') {
        await open(tester, '/add_goal', size: const Size(320, 568));
      }
      if (route != '/goal_target') {
        await open(tester, route, size: const Size(320, 568));
      } else {
        Get.toNamed(route);
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });
  }
}
