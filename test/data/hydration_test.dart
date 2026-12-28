import 'package:flutter_test/flutter_test.dart';
import 'package:onelook/data/models/hydration_plan.dart';
import 'package:onelook/data/models/water_intake.dart';
import 'package:onelook/data/utils/progress.dart';
import 'package:onelook/data/utils/weekdays.dart';

import '../support/fakes.dart';

void main() {
  test('a plan survives being saved', () {
    const plan = HydrationPlan(
        targetMl: 3000,
        glassMl: 300,
        hasReminders: false,
        startMinutes: 540,
        endMinutes: 1080,
        intervalMinutes: 90,
        days: [1, 3]);
    expect(HydrationPlan.fromMap('plan', plan.toMap()).toMap(), plan.toMap());
  });

  test('damaged plans fall back to something usable', () {
    final plan = HydrationPlan.fromMap('plan', {
      'targetMl': -5,
      'startMinutes': 1200,
      'endMinutes': 60,
      'intervalMinutes': 0,
      'days': [],
    });
    expect(plan.targetMl, HydrationPlan.minTarget);
    expect(plan.startMinutes, lessThan(plan.endMinutes));
    expect(plan.reminderMinutes, isNotEmpty);
    expect(plan.days, allWeekdays);
    expect(WaterIntake.fromMap('w', {'amountMl': -3}).amountMl, 0);
  });

  test('progress stops at the target', () {
    const progress = HydrationProgress(HydrationPlan(), 2600);
    expect(progress.value, 1);
    expect(progress.remainingMl, 0);
    expect(progress.isDone, isTrue);
  });

  test('is behind once a reminder went by without a drink', () {
    const plan = HydrationPlan(intervalMinutes: 240); // At 8, 12, 16 and 20.
    bool isBehind(int ml, int hour) =>
        HydrationProgress(plan, ml).isBehind(DateTime(2026, 7, 28, hour));
    expect(isBehind(0, 9), isFalse);
    expect(isBehind(0, 12), isTrue);
    expect(isBehind(500, 12), isFalse);
    expect(isBehind(500, 16), isTrue);

    // A Tuesday.
    final evening = DateTime(2026, 7, 28, 20);
    expect(
        const HydrationProgress(HydrationPlan(hasReminders: false), 0)
            .isBehind(evening),
        isFalse);
    expect(
        const HydrationProgress(HydrationPlan(days: [1, 3]), 0)
            .isBehind(evening),
        isFalse);
  });

  testWidgets("only counts today's drinks", (tester) async {
    setUpTestApp();
    final now = DateTime(2026, 7, 28, 12);
    final stores = FakeStores();
    stores.water
      ..put('a', WaterIntake(amountMl: 250, takenAt: now))
      ..put('b', WaterIntake(amountMl: 300, takenAt: DateTime(2026, 7, 28, 8)))
      ..put('c', WaterIntake(amountMl: 900, takenAt: DateTime(2026, 7, 27)));
    final tracker = stores.tracker(clock: () => now)..start();
    addTearDown(tracker.stop);
    await tester.pump();
    await tester.pump();
    expect(tracker.hydration, isNull);
    expect(tracker.waterTodayMl, 550);
    expect(tracker.todayWater.map((w) => w.id), ['a', 'b']);
    stores.hydration.put('plan', const HydrationPlan());
    await tester.pump();
    expect(tracker.hydration!.currentMl, 550);
  });

  test('names the days', () {
    expect(weekdaysLabel(allWeekdays), 'Every day');
    expect(weekdaysLabel([5, 4, 3, 2, 1]), 'Weekdays');
    expect(weekdaysLabel([7, 6]), 'Weekends');
    expect(weekdaysLabel([5, 1]), 'Mon, Fri');
    expect(readWeekdays(null), allWeekdays);
    expect(readWeekdays([9, 2]), [2]);
  });
}
