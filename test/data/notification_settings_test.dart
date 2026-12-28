import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/settings/notification_settings_controller.dart';
import 'package:onelook/data/models/notification_settings.dart';
import 'package:onelook/data/repository/notification_settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fakes.dart';

class _FailingRepository extends NotificationSettingsRepository {
  @override
  Future<NotificationSettings> load() async => const NotificationSettings();

  @override
  Future<void> save(NotificationSettings settings) async {
    throw Exception('disk full');
  }
}

void main() {
  setUp(() {
    setUpTestApp();
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(Get.reset);

  group('NotificationSettings', () {
    test('defaults all flags to true and supports round-trip', () {
      const original = NotificationSettings(
        isEnabled: false,
        generalProgress: true,
        unfinishedActivity: false,
        dailyGoalProgress: false,
        goalCompletion: true,
        dailyReports: false,
        monthlyReports: true,
      );

      final roundTripped = NotificationSettings.fromMap(original.toMap());
      expect(roundTripped, original);
      expect(roundTripped.hashCode, original.hashCode);
      expect(
        original.copyWith(isEnabled: true).isEnabled,
        isTrue,
      );
    });

    test('falls back to true for missing or wrongly typed values', () {
      final parsed = NotificationSettings.fromMap({
        'isEnabled': 'false',
        'generalProgress': 0,
        'unfinishedActivity': null,
        'dailyGoalProgress': false,
      });

      expect(parsed.isEnabled, isTrue);
      expect(parsed.generalProgress, isTrue);
      expect(parsed.unfinishedActivity, isTrue);
      expect(parsed.dailyGoalProgress, isFalse);
      expect(parsed.goalCompletion, isTrue);
      expect(parsed.dailyReports, isTrue);
      expect(parsed.monthlyReports, isTrue);
    });
  });

  group('NotificationSettingsRepository', () {
    test('saves and loads settings under notification_settings key', () async {
      final repo = NotificationSettingsRepository();
      const updated = NotificationSettings(
        isEnabled: false,
        dailyReports: false,
      );

      await repo.save(updated);
      final loaded = await repo.load();
      expect(loaded, updated);
    });

    test('returns defaults for corrupt or non-map JSON', () async {
      SharedPreferences.setMockInitialValues({
        'notification_settings': '{not valid json',
      });
      final repo = NotificationSettingsRepository();
      expect(await repo.load(), const NotificationSettings());

      SharedPreferences.setMockInitialValues({
        'notification_settings': '[1, 2, 3]',
      });
      expect(await repo.load(), const NotificationSettings());
    });
  });

  group('NotificationSettingsController', () {
    test('persists changes across new controller instances', () async {
      NotificationSettings? notified;
      final first = Get.put(
        NotificationSettingsController(
          onChanged: (next) async => notified = next,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      const updated = NotificationSettings(
        isEnabled: true,
        generalProgress: false,
        monthlyReports: false,
      );
      await first.change(updated);
      expect(first.settings.value, updated);
      expect(notified, updated);

      Get.delete<NotificationSettingsController>();

      final second = Get.put(NotificationSettingsController());
      await Future<void>.delayed(Duration.zero);
      expect(second.settings.value, updated);
    });

    testWidgets('rolls back when saving fails', (tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));
      final controller = Get.put(
        NotificationSettingsController(repository: _FailingRepository()),
      );
      await tester.pump();

      final initial = controller.settings.value;
      await controller.change(initial.copyWith(isEnabled: false));
      await tester.pumpAndSettle(const Duration(seconds: 4));

      expect(controller.settings.value, initial);
    });
  });

  testWidgets('settings are shared with the other phones of the user',
      (tester) async {
    final cloud = MemoryCollection<NotificationSettings>(
        (_, data) => NotificationSettings.fromMap(data), (s) => s.toMap());
    cloud.put('notifications', const NotificationSettings(dailyReports: false));
    final controller = Get.put(NotificationSettingsController(cloud: cloud));
    await tester.pump();
    expect(controller.settings.value.dailyReports, isTrue);

    controller.follow();
    await tester.pump();
    expect(controller.settings.value.dailyReports, isFalse);

    await controller
        .change(controller.settings.value.copyWith(isEnabled: false));
    await tester.pump();
    expect(cloud.items.single.isEnabled, isFalse);

    // Signing out must not change what the user saved.
    await controller.reset();
    await tester.pump();
    expect(controller.settings.value, const NotificationSettings());
    expect(cloud.items.single.isEnabled, isFalse);
  });
}
