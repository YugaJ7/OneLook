import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onelook/components/widgets/bottomsheet/time_sheet.dart';
import 'package:onelook/controllers/home/add_activity.dart';
import 'package:onelook/controllers/home/add_supplement.dart';
import 'package:onelook/controllers/home/home.dart';
import 'package:onelook/controllers/notifications/inbox_controller.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/controllers/user_controller.dart';
import 'package:onelook/data/models/supplement_model.dart';
import 'package:onelook/data/repository/auth_repository.dart';
import 'package:onelook/data/utils/time_parser.dart';
import 'package:onelook/routes/manager_routes.dart';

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
      {Object? arguments}) async {
    Get.put(stores.tracker()).start();
    addTearDown(() => Get.find<TrackerController>().stop());
    useScreenSize(tester, const Size(400, 2400));
    await tester.pumpWidget(GetMaterialApp(
      initialRoute: '/home',
      getPages: [
        GetPage(name: '/home', page: () => const Scaffold(body: Text('HOME'))),
        ...managerRoutes,
      ],
    ));
    Get.put(InboxController());
    Get.put(HomeScreenController());
    Get.toNamed(route, arguments: arguments);
    await tester.pumpAndSettle();
  }

  Future<void> pickCustomTime(WidgetTester tester) async {
    await tester.tap(find.text('Add custom time'));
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

    final saved = stores.supplements.items.single;
    expect(saved.timeOfDay, ['09:05 PM']);
    expect(find.text('HOME'), findsOneWidget);
    expect(Get.find<HomeScreenController>().todayDoses.single.name, 'Iron');
  });

  testWidgets('the time sheet starts now and keeps the form in place',
      (tester) async {
    await open(tester, '/add_supplement');
    await tester.enterText(find.byType(TextField), 'Iron');
    final before = TimeOfDay.now();
    await pickCustomTime(tester);
    final after = TimeOfDay.now();
    final time =
        Get.find<AddSupplementController>().selectedTimeOptions.single.value;
    expect(
        tryParseMinutesOfDay(time),
        anyOf(
            before.hour * 60 + before.minute, after.hour * 60 + after.minute));
    expect(tester.testTextInput.isVisible, isFalse);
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
    expect(duration.value, '30 days');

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

    expect(stores.activities.items.single.form, 'Yoga');
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('a slow save ignores taps and then closes the form',
      (tester) async {
    stores.activities.delay =
        const Duration(seconds: 20); // Longer than the timeout.
    await open(tester, '/add_activity');
    await tester.tap(find.text('Yoga'));
    await tester.tap(find.text('Morning'));
    Get.find<AddActivityController>().submitActivity();
    await tester.pump();

    await tester.tap(find.text('Add custom time'), warnIfMissed: false);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CustomTimeBottomSheet), findsNothing);

    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
    expect(find.textContaining('added successfully'), findsOneWidget);
    await tester.pump(const Duration(seconds: 20));
    await tester.pumpAndSettle();
  });

  testWidgets('activity on Mon/Wed saves days [1, 3] and editing keeps them',
      (tester) async {
    await open(tester, '/add_activity');
    await tester.tap(find.text('Yoga'));
    await tester.tap(find.text('Morning'));
    for (final day in [
      'Tuesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ]) {
      await tester.tap(find.bySemanticsLabel(day));
      await tester.pump();
    }
    await tester.tap(find.text('Add Activity').last);
    await tester.pumpAndSettle(const Duration(seconds: 4));

    final saved = stores.activities.items.single;
    expect(saved.days, [1, 3]);

    Get.toNamed('/add_activity', arguments: saved);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm changes'));
    await tester.pumpAndSettle(const Duration(seconds: 4));

    expect(stores.activities.items.single.days, [1, 3]);
  });

  testWidgets(
      'medication on certain days saves isMedication and days and editing keeps them',
      (tester) async {
    await open(tester, '/add_supplement');
    await tester.enterText(find.byType(TextField), 'Aspirin');
    await tester.tap(find.text('Medication'));
    await tester.tap(find.text('Everyday'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(SupplementModel.customDays));
    await tester.pumpAndSettle();
    for (final day in [
      'Tuesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ]) {
      await tester.tap(find.bySemanticsLabel(day));
      await tester.pump();
    }
    await tester.tap(find.text('Morning'));
    await tester.pump();
    await tester.tap(find.text('Add Supplement').last);
    await tester.pumpAndSettle(const Duration(seconds: 4));

    final saved = stores.supplements.items.single;
    expect(saved.isMedication, isTrue);
    expect(saved.frequency, SupplementModel.customDays);
    expect(saved.days, [1, 3]);

    Get.toNamed('/add_supplement', arguments: saved);
    await tester.pumpAndSettle();
    expect(find.text('Mon, Wed'), findsOneWidget);
    await tester.tap(find.text('Confirm changes'));
    await tester.pumpAndSettle(const Duration(seconds: 4));

    final updated = stores.supplements.items.single;
    expect(updated.isMedication, isTrue);
    expect(updated.days, [1, 3]);
  });
}
