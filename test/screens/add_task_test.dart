import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onelook/components/widgets/bottomsheet/time_sheet.dart';
import 'package:onelook/controllers/home/add_activity.dart';
import 'package:onelook/controllers/home/add_supplement.dart';
import 'package:onelook/controllers/home/home.dart';
import 'package:onelook/controllers/user_controller.dart';
import 'package:onelook/data/repository/auth_repository.dart';
import 'package:onelook/data/utils/time_parser.dart';
import 'package:onelook/screens/home/add_activity.dart';
import 'package:onelook/screens/home/add_supplement.dart';

import '../support/fakes.dart';

void main() {
  late FakeSupplementRepository supplements;
  late FakeActivityRepository activities;

  setUp(() {
    setUpTestApp();
    supplements = FakeSupplementRepository();
    activities = FakeActivityRepository();
    Get.put<AuthRepository>(FakeAuthRepository(), permanent: true);
    Get.put<UserController>(FakeUserController(), permanent: true);
  });
  tearDown(Get.reset);

  Future<void> open(WidgetTester tester, String route) async {
    useScreenSize(tester, const Size(400, 2400));
    await tester.pumpWidget(GetMaterialApp(
      initialRoute: '/home',
      getPages: [
        GetPage(name: '/home', page: () => const Scaffold(body: Text('HOME'))),
        GetPage(
          name: '/add_supplement',
          page: () => AddSupplementScreen(),
          binding: BindingsBuilder(() => Get.lazyPut(
              () => AddSupplementController(repository: supplements))),
        ),
        GetPage(
          name: '/add_activity',
          page: () => AddActivityScreen(),
          binding: BindingsBuilder(() =>
              Get.lazyPut(() => AddActivityController(repository: activities))),
        ),
      ],
    ));
    Get.put(HomeScreenController(repository: supplements));
    Get.toNamed(route);
    await tester.pumpAndSettle();
  }

  Future<void> pickCustomTime(WidgetTester tester) async {
    await tester.tap(find.text('Add Custom Time'));
    await tester.pumpAndSettle();
    expect(find.byType(CustomTimeBottomSheet), findsOneWidget);
    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();
  }

  testWidgets('saves a custom time, returns home and refreshes the list',
      (tester) async {
    await open(tester, '/add_supplement');

    // A validation message is still showing when the form is submitted again.
    await tester.tap(find.text('Add Supplement').last);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Missing Info'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Iron');
    final controller = Get.find<AddSupplementController>();
    controller.setCustomTime(0, 21, 5);
    await tester.pump();
    expect(find.text('09:05 PM'), findsOneWidget);
    controller.submitSupplement();
    await tester.pumpAndSettle(const Duration(seconds: 4));

    final saved = supplements.supplements.values.single;
    expect(saved.timeOfDay, ['09:05 PM']);
    expect(find.text('HOME'), findsOneWidget);
    expect(Get.find<HomeScreenController>().todayDoses.single.name, 'Iron');
  });

  testWidgets('the time sheet stores a readable time', (tester) async {
    await open(tester, '/add_supplement');
    await pickCustomTime(tester);
    final time =
        Get.find<AddSupplementController>().selectedTimeOptions.single.value;
    expect(tryParseMinutesOfDay(time), 0);
    expect(find.text('12:00 AM'), findsOneWidget);
  });

  testWidgets('custom duration is validated and can be cancelled',
      (tester) async {
    await open(tester, '/add_supplement');
    final duration = Get.find<AddSupplementController>().selectedDuration;

    Future<void> openDialog() async {
      await tester.tap(find.text(duration.value));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Custom...'));
      await tester.pumpAndSettle();
    }

    await openDialog();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(duration.value, '3 days');

    await openDialog();
    final input = find.descendant(
        of: find.byType(AlertDialog), matching: find.byType(TextField));
    for (final invalid in ['', '0', '366']) {
      await tester.enterText(input, invalid);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a number from 1 to 365'), findsOneWidget);
    }
    await tester.enterText(input, '45');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(duration.value, '45 days');
  });

  testWidgets('submitting an activity twice saves it once', (tester) async {
    await open(tester, '/add_activity');
    await tester.tap(find.text('Yoga'));
    await pickCustomTime(tester);

    final controller = Get.find<AddActivityController>();
    controller.submitActivity();
    controller.submitActivity();
    await tester.pumpAndSettle(const Duration(seconds: 4));

    expect(activities.activities.single.form, 'Yoga');
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('a slow save ignores taps and then closes the form',
      (tester) async {
    activities.delay = const Duration(seconds: 20); // Longer than the timeout.
    await open(tester, '/add_activity');
    await tester.tap(find.text('Yoga'));
    await tester.tap(find.text('Morning'));
    Get.find<AddActivityController>().submitActivity();
    await tester.pump();

    await tester.tap(find.text('Add Custom Time'), warnIfMissed: false);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CustomTimeBottomSheet), findsNothing);

    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
    expect(find.textContaining('saved on this device'), findsOneWidget);
    await tester.pump(const Duration(seconds: 20));
    await tester.pumpAndSettle();
  });
}
