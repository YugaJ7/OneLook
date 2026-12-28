import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onelook/components/navbar/navbar.dart';
import 'package:onelook/controllers/home/home.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';
import 'package:onelook/controllers/notifications/inbox_controller.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/controllers/user_controller.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/models/health_reading.dart';
import 'package:onelook/data/services/health_source.dart';
import 'package:onelook/routes/progress_routes.dart';
import 'package:onelook/screens/progress/progress.dart';

import '../support/fakes.dart';

void main() {
  late FakeStores stores;
  final now = DateTime(2026, 7, 29, 10); // Wednesday; Sunday is July 26

  setUp(() {
    setUpTestApp();
    stores = FakeStores();
  });
  tearDown(Get.reset);

  Future<void> openProgress(
    WidgetTester tester, {
    Size size = const Size(400, 1200),
  }) async {
    useScreenSize(tester, size);
    Get.put(NavbarController());
    Get.put(stores.tracker(clock: () => now)).start();
    addTearDown(() => Get.find<TrackerController>().stop());

    await tester.pumpWidget(GetMaterialApp(
      initialRoute: '/navbar',
      getPages: [
        GetPage(name: '/navbar', page: () => const ProgressScreen()),
        GetPage(
          name: '/watch',
          page: () => const Scaffold(body: Text('WATCH')),
        ),
        ...progressRoutes,
      ],
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('shows empty banner and Link watch when no data and unlinked',
      (tester) async {
    await openProgress(tester);
    expect(
      find.text('No readings this week. Link your watch or log a reading.'),
      findsOneWidget,
    );
    expect(find.text('Link watch'), findsOneWidget);
  });

  testWidgets('hides Link watch when watch is already linked', (tester) async {
    stores.health.state = HealthLink.linked;
    await openProgress(tester);
    expect(find.text('Link watch'), findsNothing);
    expect(find.text('No readings this week. Open a chart to log one.'),
        findsOneWidget);
  });

  testWidgets('renders gaps without inventing values and switches weeks',
      (tester) async {
    // Current week (July 26 - Aug 1): Sun=14, Mon=gap, Tue=18
    stores.readings.put(
      'r1',
      HealthReading(
        metric: HealthMetric.breathRate,
        value: 14,
        takenAt: DateTime(2026, 7, 26, 9),
      ),
    );
    stores.readings.put(
      'r2',
      HealthReading(
        metric: HealthMetric.breathRate,
        value: 18,
        takenAt: DateTime(2026, 7, 28, 9),
      ),
    );
    // Previous week (July 19 - 25): Wed=16
    stores.readings.put(
      'r3',
      HealthReading(
        metric: HealthMetric.breathRate,
        value: 16,
        takenAt: DateTime(2026, 7, 22, 9),
      ),
    );

    await openProgress(tester);
    expect(
      find.bySemanticsLabel(
        'Breath Rate: Sun 14 BrPM, Mon No data, Tue 18 BrPM, Wed No data, '
        'Thu No data, Fri No data, Sat No data',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('19 - 25'));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(
        'Breath Rate: Sun No data, Mon No data, Tue No data, Wed 16 BrPM, '
        'Thu No data, Fri No data, Sat No data',
      ),
      findsOneWidget,
    );
  });

  testWidgets('opens details and logs valid and invalid readings',
      (tester) async {
    await openProgress(tester);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Body Temperature'));
    await tester.pumpAndSettle();
    expect(find.text('Body Temperature details'), findsOneWidget);
    expect(find.text('Weekly summary'), findsOneWidget);
    expect(find.text('Insights for you'), findsOneWidget);
    expect(find.text('These are general tips, not medical advice.'),
        findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log a reading'));
    await tester.pumpAndSettle();

    // Invalid reading shows inline error and does not save.
    await tester.enterText(find.byType(TextField), '99');
    await tester.tap(find.text('Save reading'));
    await tester.pump();
    expect(find.textContaining('Enter a value between'), findsOneWidget);
    expect(stores.readings.items, isEmpty);

    // Comma decimal separator is accepted and saves.
    await tester.enterText(find.byType(TextField), '36,8');
    await tester.tap(find.text('Save reading'));
    await tester.pumpAndSettle(const Duration(seconds: 4));

    expect(stores.readings.items, hasLength(1));
    expect(stores.readings.items.single.value, 36.8);
    expect(stores.readings.items.single.metric, HealthMetric.temperature);
    expect(find.text('Body Temperature details'), findsOneWidget);
  });

  testWidgets('a logged reading can be deleted', (tester) async {
    HealthReading reading(String id, double value, DateTime at) =>
        HealthReading(
            id: id, metric: HealthMetric.heartRate, value: value, takenAt: at);
    stores.readings.put('a', reading('a', 72, DateTime(2026, 7, 28, 9, 5)));
    stores.readings.put('b', reading('b', 190, DateTime(2026, 7, 29, 9)));
    stores.readings.put('c', reading('c', 65, DateTime(2026, 7, 20, 9)));
    await openProgress(tester, size: const Size(400, 2400));
    await tester.tap(find.text('Heart Rate'));
    await tester.pumpAndSettle();
    expect(find.text('Your readings'), findsOneWidget);
    expect(find.text('7/28, 09:05 AM'), findsOneWidget);
    expect(find.text('65 BPM'), findsNothing); // Another week.

    await tester.tap(find.byTooltip('Delete').first);
    await tester.pumpAndSettle();
    expect(find.text('190 BPM'), findsNothing);
    expect(find.text('72 BPM'), findsOneWidget);
  });

  testWidgets('validates blood pressure and logs ECG pills', (tester) async {
    await openProgress(tester);

    // Blood pressure validation
    await tester.scrollUntilVisible(
      find.text('Blood Pressure'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Blood Pressure'));
    await tester.tap(find.text('Blood Pressure'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log a reading'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '110');
    await tester.enterText(fields.at(1), '120'); // >= systolic
    await tester.tap(find.text('Save reading'));
    await tester.pump();
    expect(find.text('Diastolic must be lower than systolic.'), findsOneWidget);

    await tester.enterText(fields.at(1), '75');
    await tester.tap(find.text('Save reading'));
    await tester.pumpAndSettle(const Duration(seconds: 4));

    final bp = stores.readings.items.single;
    expect((bp.value, bp.secondValue), (110, 75));

    // Close details and open ECG
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Electrocardiogram (ECG)'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Electrocardiogram (ECG)'));
    await tester.tap(find.text('Electrocardiogram (ECG)'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log a reading'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Irregular'));
    await tester.pump();
    await tester.tap(find.text('Save reading'));
    await tester.pumpAndSettle(const Duration(seconds: 4));

    expect(stores.readings.items, hasLength(2));
    expect(stores.readings.items.last.value, HealthReading.ecgIrregular);
  });

  testWidgets('all three screens fit 320x568 without layout errors',
      (tester) async {
    await openProgress(tester, size: const Size(320, 568));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Breath Rate'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log a reading'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('back on a tab returns to Home', (tester) async {
    useScreenSize(tester, const Size(400, 900));
    final navbar = Get.put(NavbarController());
    Get.put(stores.tracker(clock: () => now)).start();
    addTearDown(() => Get.find<TrackerController>().stop());
    Get.put(InboxController());
    Get.put<UserController>(FakeUserController());
    Get.put(HomeScreenController());
    navbar.changeIndex(3);
    await tester.pumpWidget(GetMaterialApp(home: Navbar()));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(navbar.selectedIndex.value, NavbarController.homeTab);
  });
}
