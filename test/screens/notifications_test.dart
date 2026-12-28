import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';
import 'package:onelook/controllers/notifications/inbox_controller.dart';
import 'package:onelook/controllers/notifications/reminder_controller.dart';
import 'package:onelook/controllers/settings/notification_settings_controller.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/data/models/hydration_plan.dart';
import 'package:onelook/data/models/notification_settings.dart';
import 'package:onelook/data/models/planned_reminder.dart';
import 'package:onelook/data/services/notification_service.dart';
import 'package:onelook/screens/notifications/notifications.dart';
import 'package:onelook/screens/settings/notification_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fakes.dart';

class FakeNotificationService implements NotificationService {
  int permissionRequests = 0;
  List<PlannedReminder> scheduled = const [];
  final List<String> shown = [];

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return true;
  }

  bool isOnTime = false;
  int schedules = 0;

  @override
  Future<bool> canBeOnTime() async => isOnTime;

  @override
  Future<void> requestOnTime() async => isOnTime = true;

  @override
  Future<void> schedule(List<PlannedReminder> reminders) async {
    schedules++;
    scheduled = reminders;
  }

  @override
  Future<void> cancelAll() async {
    scheduled = const [];
    shown.clear();
  }

  @override
  Future<void> show(String title, String body) async => shown.add(body);
}

void main() {
  late FakeStores stores;
  late TrackerController tracker;

  setUp(() {
    setUpTestApp();
    SharedPreferences.setMockInitialValues({});
    stores = FakeStores();
  });
  tearDown(Get.reset);

  void startTracker({DateTime? now}) {
    tracker = Get.put(stores.tracker(clock: now == null ? null : () => now));
    addTearDown(tracker.stop);
  }

  group('inbox', () {
    final now = DateTime(2026, 7, 15, 9);

    Future<void> open(WidgetTester tester) async {
      startTracker(now: now);
      tracker.start();
      Get.put(NavbarController());
      Get.put(InboxController());
      await tester.pumpWidget(GetMaterialApp(home: NotificationsScreen()));
      await tester.pumpAndSettle();
    }

    testWidgets('lists what is open now, and a deleted entry stays away',
        (tester) async {
      stores.activities.put('a', activity());
      stores.sessions.put('s', session(at: now));
      stores.goals.put('g', goal(kind: GoalKind.exercise, target: 10));
      stores.supplements
          .put('d', supplement(times: ['8:00 AM', '9:00 PM'], createdAt: now));
      await open(tester);
      expect(find.text('You have achieved your Daily Exercise Goal'),
          findsOneWidget);
      expect(find.text('Finish your Walking. Just 67% left for today'),
          findsOneWidget);
      final dose = find.text('Remember to take your daily dose of Vitamin D');
      expect(dose, findsOneWidget); // Not the evening one.

      await tester.drag(dose, const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(dose, findsNothing);

      Get.delete<InboxController>(force: true);
      final reopened = Get.put(InboxController());
      await tester.pumpAndSettle();
      expect(reopened.items, hasLength(2));

      await reopened.clear();
      expect(reopened.items, hasLength(3));
    });

    testWidgets('lists a dose as soon as its first reminder came',
        (tester) async {
      stores.supplements.put(
          'd',
          supplement(
              times: ['9:10 AM', '9:11 AM'],
              createdAt: now,
              reminderBefore: true));
      await open(tester);
      expect(find.text('Remember to take your daily dose of Vitamin D'),
          findsOneWidget);
    });

    testWidgets('says so when there is nothing', (tester) async {
      await open(tester);
      expect(find.text("You're all caught up."), findsOneWidget);
    });
  });

  group('reminders', () {
    late FakeNotificationService service;

    Future<void> run(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
    }

    Future<void> open(WidgetTester tester) async {
      startTracker();
      service = FakeNotificationService();
      Get.put(NotificationSettingsController());
      Get.put(ReminderController(service));
      tracker.start();
      await run(tester);
    }

    testWidgets('are planned after sign-in and removed after sign-out',
        (tester) async {
      await open(tester);
      expect(service.permissionRequests, 1);
      final reports = service.scheduled.length;
      expect(reports, greaterThan(0));

      stores.activities.put('a', activity());
      await run(tester);
      expect(service.scheduled.length, greaterThan(reports));

      tracker.stop();
      await run(tester);
      expect(service.scheduled, isEmpty);
      expect(service.permissionRequests, 1);
    });

    testWidgets('are left alone until something changes', (tester) async {
      await open(tester);
      final schedules = service.schedules;
      tracker.steps.refresh();
      await run(tester);
      expect(service.schedules, schedules);

      await Get.find<ReminderController>().requestOnTime();
      await run(tester);
      expect(service.schedules, schedules + 1);
      expect(Get.find<ReminderController>().isOnTime.value, isTrue);
    });

    testWidgets('can be put on time from the settings', (tester) async {
      await open(tester);
      await tester
          .pumpWidget(const GetMaterialApp(home: NotificationSettingsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('On-time reminders'), findsOneWidget);

      await tester.tap(find.text('Allow'));
      await run(tester);
      await tester.pumpAndSettle();

      expect(service.isOnTime, isTrue);
      expect(find.text('On-time reminders'), findsNothing);
    });

    testWidgets('follow the water that was drunk', (tester) async {
      stores.hydration.put('plan', const HydrationPlan());
      await open(tester);
      int planned() => service.scheduled
          .where((r) => r.category == ReminderCategory.hydration)
          .length;
      expect(planned(), greaterThan(0));
      stores.hydration.put('plan', const HydrationPlan(hasReminders: false));
      await run(tester);
      expect(planned(), 0);
    });

    testWidgets('announce a reached goal once', (tester) async {
      stores.goals.put('g', goal(kind: GoalKind.exercise, target: 10));
      stores.sessions.put('s', session(at: DateTime.now()));
      await open(tester);
      expect(service.shown, hasLength(1));

      // The progress is gone for a moment, then back.
      stores.sessions.docs.clear();
      stores.activities.put('a', activity());
      await run(tester);
      stores.sessions.put('s', session(at: DateTime.now()));
      await run(tester);
      expect(service.shown, hasLength(1));
    });

    testWidgets('are cleared at once when the user logs out', (tester) async {
      stores.goals.put('g', goal(kind: GoalKind.exercise, target: 10));
      stores.sessions.put('s', session(at: DateTime.now()));
      await open(tester);
      final settings = Get.find<NotificationSettingsController>();
      await settings.change(const NotificationSettings(goalCompletion: false));
      expect(service.scheduled, isNotEmpty);
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getStringList('announced_goals'), hasLength(1));

      tracker.stop();
      await Get.find<ReminderController>().clear();
      await settings.reset();
      expect(service.scheduled, isEmpty);
      expect(preferences.getStringList('announced_goals'), isNull);
      expect(settings.settings.value.goalCompletion, isTrue);
      await run(tester);
      expect(service.scheduled, isEmpty);
    });

    testWidgets('stop when notifications are turned off', (tester) async {
      await open(tester);
      await Get.find<NotificationSettingsController>()
          .change(const NotificationSettings(isEnabled: false));
      await run(tester);
      expect(service.scheduled, isEmpty);
    });

    testWidgets('a reached goal is announced once', (tester) async {
      stores.goals.put('g', goal(kind: GoalKind.exercise, target: 10));
      await open(tester);
      expect(service.shown, isEmpty);
      stores.sessions.put('s', session(at: DateTime.now()));
      await run(tester);
      stores.sessions.put('t', session(at: DateTime.now()));
      await run(tester);
      expect(service.shown, ['You reached your Daily Exercise Goal.']);
    });
  });
}
