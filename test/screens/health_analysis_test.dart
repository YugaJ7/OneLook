import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/models/daily_total.dart';
import 'package:onelook/data/services/health_source.dart';
import 'package:onelook/routes/progress_routes.dart';
import 'package:onelook/screens/progress/health_analysis.dart';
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

  Future<void> openRoute(
    WidgetTester tester,
    String initialRoute, {
    Size size = const Size(412, 915),
    double textScale = 1.0,
  }) async {
    useScreenSize(tester, size);
    Get.put(NavbarController());
    Get.put(stores.tracker(clock: () => now)).start();
    addTearDown(() => Get.find<TrackerController>().stop());

    await tester.pumpWidget(GetMaterialApp(
      initialRoute: initialRoute,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      getPages: [
        GetPage(name: '/progress', page: () => const ProgressScreen()),
        GetPage(
          name: '/watch',
          page: () => const Scaffold(body: Text('WATCH')),
        ),
        ...progressRoutes,
      ],
    ));
    await tester.pumpAndSettle();
  }

  List<DailyTotal> sampleTotals() => [
        // Current week (July 26 - 28 finished; July 29 is today)
        DailyTotal(HealthTotal.steps, DateTime(2026, 7, 26), 10000),
        DailyTotal(HealthTotal.steps, DateTime(2026, 7, 27), 12000),
        DailyTotal(HealthTotal.steps, DateTime(2026, 7, 28), 8000),
        DailyTotal(HealthTotal.sleep, DateTime(2026, 7, 26), 450),
        DailyTotal(HealthTotal.sleep, DateTime(2026, 7, 27), 430),
        DailyTotal(HealthTotal.sleep, DateTime(2026, 7, 28), 440),
        DailyTotal(HealthTotal.distance, DateTime(2026, 7, 26), 6.2),
        DailyTotal(HealthTotal.calories, DateTime(2026, 7, 26), 420),
        DailyTotal(HealthTotal.water, DateTime(2026, 7, 26), 1800),
        // Previous week (July 19 - 25) for week-over-week comparison
        DailyTotal(HealthTotal.steps, DateTime(2026, 7, 19), 5000),
        DailyTotal(HealthTotal.steps, DateTime(2026, 7, 20), 5000),
        DailyTotal(HealthTotal.steps, DateTime(2026, 7, 21), 5000),
      ];

  testWidgets('shows insights and total cards for given totals',
      (tester) async {
    stores.health.state = HealthLink.linked;
    stores.health.totals = sampleTotals();
    await openRoute(tester, '/health_analysis');

    expect(find.text('Weekly analysis'), findsOneWidget);
    expect(find.text('Insights'), findsOneWidget);
    expect(find.text('100% more steps than the week before'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Good: 100% more steps')),
        findsOneWidget);
    expect(find.text('Steps'), findsOneWidget);
    expect(find.text('10 000 a day'), findsOneWidget);
    expect(find.text('+100% vs. week before'), findsOneWidget);
    expect(find.text('10k'), findsOneWidget);

    final scrollable = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('Distance'),
      300,
      scrollable: scrollable,
    );
    expect(find.text('Distance'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Active calories'),
      300,
      scrollable: scrollable,
    );
    expect(find.text('Active calories'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Sleep'),
      300,
      scrollable: scrollable,
    );
    expect(find.text('Sleep'), findsOneWidget);
    expect(find.text('7h 20min a night'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(
          'These figures are for information and are not medical advice.'),
      300,
      scrollable: scrollable,
    );
    expect(find.text('Water'), findsOneWidget);
    expect(
      find.text(
          'These figures are for information and are not medical advice.'),
      findsOneWidget,
    );
  });

  testWidgets('shows empty state with Link watch when unlinked',
      (tester) async {
    await openRoute(tester, '/health_analysis');

    expect(find.text('No fitness data for this week yet.'), findsOneWidget);
    expect(find.text('Link watch'), findsOneWidget);

    await tester.tap(find.text('Link watch'));
    await tester.pumpAndSettle();
    expect(find.text('WATCH'), findsOneWidget);
  });

  testWidgets('Allow more data links again when partial access',
      (tester) async {
    stores.health.state = HealthLink.linked;
    stores.health.hasFullAccess = false;
    stores.health.totals = [
      DailyTotal(HealthTotal.steps, DateTime(2026, 7, 26), 6000),
    ];

    await openRoute(tester, '/health_analysis');
    expect(
      find.text(
          'Allow distance, calories, sleep and water for a fuller analysis.'),
      findsOneWidget,
    );
    expect(find.text('Allow more data'), findsOneWidget);

    stores.health.hasFullAccess = true;
    await tester.tap(find.text('Allow more data'));
    await tester.pumpAndSettle();
    expect(find.text('Allow more data'), findsNothing);
  });

  testWidgets('Weekly analysis tile on Progress opens HealthAnalysisScreen',
      (tester) async {
    await openRoute(tester, '/progress');

    expect(find.text('Weekly analysis'), findsOneWidget);
    expect(
        find.text('Steps, sleep, calories and what changed'), findsOneWidget);

    await tester.tap(find.text('Weekly analysis'));
    await tester.pumpAndSettle();
    expect(find.byType(HealthAnalysisScreen), findsOneWidget);
  });

  testWidgets('renders without exceptions at 320x568 with 1.5x text',
      (tester) async {
    stores.health.state = HealthLink.linked;
    stores.health.hasFullAccess = false;
    stores.health.totals = sampleTotals();

    await openRoute(
      tester,
      '/health_analysis',
      size: const Size(320, 568),
      textScale: 1.5,
    );
    expect(tester.takeException(), isNull);

    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders without exceptions at 412x915', (tester) async {
    stores.health.state = HealthLink.linked;
    stores.health.hasFullAccess = false;
    stores.health.totals = sampleTotals();

    await openRoute(
      tester,
      '/health_analysis',
      size: const Size(412, 915),
    );
    expect(tester.takeException(), isNull);
  });
}
