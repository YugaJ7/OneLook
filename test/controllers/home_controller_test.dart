import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/home/home.dart';
import 'package:onelook/controllers/notifications/inbox_controller.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/controllers/user_controller.dart';

import '../support/fakes.dart';

void main() {
  late FakeStores stores;
  late FakeSupplementRepository repository;

  setUp(() {
    setUpTestApp();
    stores = FakeStores();
    repository = stores.supplements;
    Get.put<UserController>(FakeUserController(), permanent: true);
  });
  tearDown(Get.reset);

  Future<HomeScreenController> pumpController(WidgetTester tester) async {
    await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));
    Get.put(stores.tracker()).start();
    addTearDown(() => Get.find<TrackerController>().stop());
    Get.put(InboxController());
    final controller = Get.put(HomeScreenController());
    await tester.pump();
    return controller;
  }

  testWidgets('one expired or legacy supplement does not hide the others',
      (tester) async {
    repository
      ..put(
          'expired',
          supplement(
              name: 'Expired',
              days: 3,
              createdAt: DateTime.now().subtract(const Duration(days: 3))))
      ..put('legacy', supplement(name: 'Legacy', times: ['Custom']))
      ..put('normal', supplement(name: 'Normal'));
    final controller = await pumpController(tester);
    expect(controller.todayDoses.map((d) => d.name), ['Normal', 'Legacy']);
  });

  testWidgets('checking a dose saves it and moves it to the end',
      (tester) async {
    repository.put('a', supplement(times: ['8:00 AM', '8:00 PM']));
    final controller = await pumpController(tester);

    await controller.toggleDoseCheck(controller.todayDoses.first);

    expect(repository.updates, [('a', 0, 'dose_0', true)]);
    expect(controller.todayDoses.map((d) => (d.doseIndex, d.isChecked)),
        [(1, false), (0, true)]);
  });

  testWidgets('a dose that fails to save is unchecked again', (tester) async {
    repository.put('a', supplement());
    final controller = await pumpController(tester);
    repository.error = Exception('denied');

    await controller.toggleDoseCheck(controller.todayDoses.first);
    await tester.pump();

    expect(controller.todayDoses.single.isChecked, isFalse);
    expect(find.textContaining("Couldn't update"), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  testWidgets('a tapped dose is checked before it is saved', (tester) async {
    repository.put('a', supplement());
    final controller = await pumpController(tester);

    final saving = controller.toggleDoseCheck(controller.todayDoses.single);

    expect(controller.todayDoses.single.isChecked, isTrue);
    await saving;
    await tester.pump();
    expect(controller.todayDoses.single.isChecked, isTrue);
  });

  testWidgets('shows a supplement as soon as it is added', (tester) async {
    final controller = await pumpController(tester);
    expect(controller.todayDoses, isEmpty);
    repository.put('a', supplement());
    await tester.pump();
    expect(controller.todayDoses, hasLength(1));
  });
}
