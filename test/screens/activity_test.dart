import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/controllers/activity/timer_controller.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/data/services/health_source.dart';
import 'package:onelook/routes/activity_routes.dart';
import 'package:onelook/screens/activity/activity.dart';

import '../support/fakes.dart';

void main() {
  late FakeStores stores;
  late DateTime now;

  setUp(() {
    setUpTestApp();
    stores = FakeStores();
    now = DateTime(2026, 7, 15, 9);
  });
  tearDown(Get.reset);

  Future<void> pumpApp(WidgetTester tester,
      {Size size = const Size(400, 900)}) async {
    useScreenSize(tester, size);
    Get.put(NavbarController());
    Get.put(stores.tracker(clock: () => now)).start();
    addTearDown(() => Get.find<TrackerController>().stop());
    await tester.pumpWidget(GetMaterialApp(
      initialRoute: '/navbar',
      getPages: [
        GetPage(name: '/navbar', page: () => const ActivityScreen()),
        for (final page in activityRoutes)
          page.name == '/timer'
              ? page.copy(
                  binding: BindingsBuilder(() {
                    Get.put<TimerController>(TimerController(
                        Get.arguments as String,
                        clock: () => now));
                  }),
                )
              : page,
      ],
    ));
    await tester.pumpAndSettle();
  }

  // A running timer never settles.
  Future<void> openTimer(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> passTime(WidgetTester tester, Duration time) async {
    now = now.add(time);
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('saves the time, steps and calories of an activity',
      (tester) async {
    stores.activities.put('a', activity());
    stores.health.state = HealthLink.linked;
    await pumpApp(tester);
    await openTimer(tester, 'Start exercise');
    await passTime(tester, const Duration(minutes: 30));
    expect(find.text('30:00'), findsOneWidget);

    await tester.tap(find.byType(CloseIconButton));
    await tester.pumpAndSettle();
    expect(find.text('You have finished\nWalking'), findsOneWidget);
    expect(find.text('4 200'), findsOneWidget);
    final saved = stores.sessions.items.single;
    expect((saved.elapsed.inMinutes, saved.steps, saved.calories),
        (30, 4200, 123));

    await tester.tap(find.text('Back to Home'));
    await tester.pumpAndSettle();
    expect(find.byType(CheckCircle), findsOneWidget);
  });

  testWidgets('a paused timer stands still', (tester) async {
    stores.activities.put('a', activity());
    await pumpApp(tester);
    await openTimer(tester, 'Start exercise');
    await passTime(tester, const Duration(seconds: 12));
    await tester.tap(find.byTooltip('Pause'));
    await passTime(tester, const Duration(minutes: 5));
    expect(find.text('00:12'), findsOneWidget);
    await tester.tap(find.byTooltip('Play'));
    await passTime(tester, const Duration(seconds: 3));
    expect(find.text('00:15'), findsOneWidget);
    Get.find<TimerController>().togglePlay();
  });

  testWidgets('continues an exercise and says when time is left',
      (tester) async {
    stores.activities.put('a', activity());
    stores.sessions.put('s', session(at: now));
    await pumpApp(tester);
    expect(find.text('33%'), findsOneWidget);
    expect(find.text('10min of 30min'), findsOneWidget);
    await openTimer(tester, 'Continue exercise');
    expect(find.text('10:00'), findsOneWidget);
    await passTime(tester, const Duration(minutes: 5));
    await tester.tap(find.byType(CloseIconButton));
    await tester.pumpAndSettle();
    expect(find.text('Your Walking\ntime is saved'), findsOneWidget);
    expect(stores.sessions.items.last.elapsed.inMinutes, 5);
  });

  testWidgets('breath training ends by itself', (tester) async {
    stores.activities.put('a', activity(form: 'Breathing', duration: '0h 5m'));
    await pumpApp(tester);
    await openTimer(tester, 'Start exercise');
    expect(find.text('Breathe in'), findsOneWidget);
    await tester.tap(find.byTooltip('Forward 10 seconds'));
    await passTime(tester, const Duration(seconds: 5));
    expect(find.text('00:15'), findsOneWidget);
    expect(find.text('0:15'), findsOneWidget);
    expect(find.text('Breathe out'), findsOneWidget);

    await passTime(tester, const Duration(minutes: 9));
    await tester.pumpAndSettle();
    expect(find.text('You have completed\nBreath Training'), findsOneWidget);
    expect(stores.sessions.items.single.elapsed, const Duration(minutes: 5));
  });

  testWidgets('celebrates a daily goal the moment it is reached',
      (tester) async {
    stores.activities.put('a', activity());
    stores.goals.put('g', goal(kind: GoalKind.exercise, target: 30));
    await pumpApp(tester);
    await openTimer(tester, 'Start exercise');
    await passTime(tester, const Duration(minutes: 31));
    await tester.tap(find.byType(CloseIconButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back to Home'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Exercise Goal for today'), findsOneWidget);
  });

  testWidgets('time is kept when saving fails', (tester) async {
    stores.activities.put('a', activity());
    await pumpApp(tester);
    stores.sessions.error = Exception('denied');
    await openTimer(tester, 'Start exercise');
    await passTime(tester, const Duration(minutes: 1));
    await tester.tap(find.byType(CloseIconButton));
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(find.text('01:00'), findsOneWidget);
    stores.sessions.error = null;
    await tester.tap(find.byType(CloseIconButton));
    await tester.pumpAndSettle();
    expect(stores.sessions.items.single.elapsed.inMinutes, 1);
  });

  testWidgets('links the watch', (tester) async {
    await pumpApp(tester);
    Get.toNamed('/watch');
    await tester.pumpAndSettle();
    await tester.tap(find.text('How to fix'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go to Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Your Watch is\nsynchronized'), findsOneWidget);
  });

  testWidgets('opens the settings when access is refused', (tester) async {
    stores.health.stateAfterLink = HealthLink.notLinked;
    await pumpApp(tester);
    Get.toNamed('/watch_help');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go to Settings'));
    await tester.pumpAndSettle();
    expect(stores.health.settingsOpened, 1);
  });

  for (final form in ['Walking', 'Breathing']) {
    testWidgets('$form timer fits a small phone', (tester) async {
      await pumpApp(tester, size: const Size(320, 480));
      Get.toNamed('/timer', arguments: form);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      Get.find<TimerController>().togglePlay();
      await tester.pump(const Duration(seconds: 3));
    });
  }

  testWidgets('any activity can be started', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Start activity now'));
    await tester.pumpAndSettle();
    await openTimer(tester, 'Yoga');
    expect(find.byTooltip('Pause'), findsOneWidget);
    Get.find<TimerController>().togglePlay();
    await tester.pumpAndSettle();
  });

  testWidgets('steps that were counted already are not added again',
      (tester) async {
    stores.goals.put('g', goal());
    stores.health
      ..state = HealthLink.linked
      ..stepCount = 9000;
    await pumpApp(tester);
    Get.toNamed('/timer', arguments: 'Walking');
    await tester.pump();
    await passTime(tester, const Duration(minutes: 5));
    await tester.tap(find.byType(CloseIconButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back to Home'));
    await tester.pumpAndSettle();
    expect(find.textContaining('You have achieved'), findsNothing);
  });
}
