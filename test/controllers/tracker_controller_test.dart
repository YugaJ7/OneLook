import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/models/health_reading.dart';
import 'package:onelook/data/services/health_source.dart';

import '../support/fakes.dart';

void main() {
  late FakeStores stores;
  late TrackerController tracker;
  final now = DateTime(2026, 7, 15, 18);

  setUp(() {
    setUpTestApp();
    stores = FakeStores();
    tracker = stores.tracker(clock: () => now);
  });

  Future<void> start(WidgetTester tester) async {
    addTearDown(tracker.stop);
    tracker.start();
    expect(tracker.isLoading, isTrue);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('forgets everything when the user signs out', (tester) async {
    stores.activities.put('a', activity());
    stores.health.state = HealthLink.linked;
    await start(tester);
    expect(tracker.isLoading, isFalse);
    expect(tracker.activities, hasLength(1));
    expect(tracker.steps[GoalRange.daily], 4200);

    tracker.stop();
    stores.activities.put('b', activity());
    await tester.pump();
    expect(tracker.activities, isEmpty);
    expect(tracker.steps, isEmpty);
  });

  testWidgets('a failed load is reported, and refreshing retries it',
      (tester) async {
    stores.goals.loadError = Exception('denied');
    await start(tester);
    expect(tracker.loadError.value, isTrue);

    stores.goals
      ..loadError = null
      ..put('g', goal());
    await tracker.refreshAll();
    await tester.pump();
    expect(tracker.loadError.value, isFalse);
    expect(tracker.goals, hasLength(1));
  });

  testWidgets('steps appear once the phone is linked', (tester) async {
    stores.goals.put('g', goal());
    await start(tester);
    expect(tracker.goalProgressList.single.current, isNull);
    expect(await tracker.linkHealth(), HealthLink.linked);
    expect(tracker.goalProgressList.single.current, 4200);
  });

  testWidgets('the latest reading wins, wherever it came from', (tester) async {
    HealthReading at(int hour, double value) => HealthReading(
        metric: HealthMetric.heartRate,
        value: value,
        takenAt: DateTime(2026, 7, 15, hour));
    stores.readings.put('r', at(9, 60));
    stores.health
      ..state = HealthLink.linked
      ..measured = [at(12, 75), at(8, 90)];
    await start(tester);
    expect(tracker.latestReading(HealthMetric.heartRate)!.label, '75 BPM');
    expect(tracker.latestReading(HealthMetric.temperature), isNull);
  });

  testWidgets('health is read again when the app is reopened', (tester) async {
    await start(tester);
    stores.health.state = HealthLink.linked;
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
    expect(tracker.healthLink.value, HealthLink.linked);
  });
}
