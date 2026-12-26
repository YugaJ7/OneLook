import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/home/home.dart';
import 'package:onelook/controllers/user_controller.dart';

import '../support/fakes.dart';

void main() {
  late FakeSupplementRepository repository;

  setUp(() {
    setUpTestApp();
    repository = FakeSupplementRepository();
    Get.put<UserController>(FakeUserController(), permanent: true);
  });
  tearDown(Get.reset);

  Future<HomeScreenController> pumpController(WidgetTester tester) async {
    await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));
    final controller = Get.put(HomeScreenController(repository: repository));
    await tester.pump();
    return controller;
  }

  testWidgets('one expired or legacy supplement does not hide the others',
      (tester) async {
    repository.supplements.addAll({
      'expired': supplement(
          name: 'Expired',
          days: 3,
          createdAt: DateTime.now().subtract(const Duration(days: 3))),
      'legacy': supplement(name: 'Legacy', times: ['Custom']),
      'normal': supplement(name: 'Normal'),
    });
    final controller = await pumpController(tester);
    expect(controller.todayDoses.map((d) => d.name), ['Normal', 'Legacy']);
  });

  testWidgets('checking a dose saves it and moves it to the end',
      (tester) async {
    repository.supplements['a'] = supplement(times: ['8:00 AM', '8:00 PM']);
    final controller = await pumpController(tester);

    await controller.toggleDoseCheck(docId: 'a', dayIndex: 0, doseIndex: 0);

    expect(repository.updates, [('a', 0, 'dose_0', true)]);
    expect(controller.todayDoses.map((d) => (d.doseIndex, d.isChecked)),
        [(1, false), (0, true)]);
  });

  testWidgets('a dose that fails to save is unchecked again', (tester) async {
    repository.supplements['a'] = supplement();
    final controller = await pumpController(tester);
    repository.error = Exception('denied');

    await controller.toggleDoseCheck(docId: 'a', dayIndex: 0, doseIndex: 0);
    await tester.pump();

    expect(controller.todayDoses.single.isChecked, isFalse);
    expect(find.textContaining("Couldn't update"), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  testWidgets('reloads the doses when the app is resumed', (tester) async {
    final controller = await pumpController(tester);
    expect(controller.todayDoses, isEmpty);
    repository.supplements['a'] = supplement();

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();

    expect(controller.todayDoses, hasLength(1));
  });
}
