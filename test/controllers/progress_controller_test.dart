import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/progress/progress_controller.dart';
import 'package:onelook/controllers/tracker_controller.dart';

import '../support/fakes.dart';

void main() {
  late DateTime now;
  late TrackerController tracker;
  late ProgressController progress;
  final sunday = DateTime(2026, 7, 26);
  final nextSunday = DateTime(2026, 8, 2);

  setUp(() {
    setUpTestApp();
    now = DateTime(2026, 8, 1, 23, 59); // A Saturday.
    tracker = Get.put(FakeStores().tracker(clock: () => now));
    progress = Get.put(ProgressController());
  });
  tearDown(Get.reset);

  Future<void> passMidnight() async {
    now = DateTime(2026, 8, 2, 0, 1);
    await tracker.refreshAll();
  }

  test('moves on to the new week when it starts', () async {
    expect(progress.weekStart.value, sunday);
    await passMidnight();
    expect(progress.weekStart.value, nextSunday);
    expect(progress.weeks.last, nextSunday);
  });

  test('stays on an earlier week that was chosen', () async {
    final earlier = DateTime(2026, 7, 12);
    progress.select(earlier);
    await passMidnight();
    expect(progress.weekStart.value, earlier);

    progress.showCurrentWeek();
    expect(progress.weekStart.value, nextSunday);
  });
}
