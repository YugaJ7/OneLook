import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/constants/app_links.dart';
import 'package:onelook/controllers/settings/notification_settings_controller.dart';
import 'package:onelook/data/repository/notification_settings_repository.dart';
import 'package:onelook/routes/settings_routes.dart';
import 'package:onelook/screens/settings/activity_manager.dart';
import 'package:onelook/screens/settings/contact_us.dart';
import 'package:onelook/screens/settings/notification_group.dart';
import 'package:onelook/screens/settings/notification_settings.dart';
import 'package:onelook/screens/settings/setting.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fakes.dart';

void main() {
  setUp(() {
    setUpTestApp();
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(Get.reset);

  List<GetPage> testPages() => [
        GetPage(name: '/settings', page: () => const SettingScreen()),
        GetPage(name: '/personal_data', page: () => const Text('PERSONAL')),
        GetPage(name: '/activities', page: () => const Text('ACTIVITIES')),
        GetPage(name: '/supplements', page: () => const Text('SUPPLEMENTS')),
        GetPage(name: '/goals', page: () => const Text('GOALS')),
        ...settingsRoutes,
      ];

  group('Settings navigation', () {
    testWidgets('Settings rows navigate to expected routes', (tester) async {
      await tester.pumpWidget(
        GetMaterialApp(initialRoute: '/settings', getPages: testPages()),
      );

      await tester.tap(find.text('Activity Manager'));
      await tester.pumpAndSettle();
      expect(find.byType(ActivityManagerScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Notification Settings'));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationSettingsScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Personal Data'));
      await tester.pumpAndSettle();
      expect(find.text('PERSONAL'), findsOneWidget);

      Get.back();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Contact Us'));
      await tester.pumpAndSettle();
      expect(find.byType(ContactUsScreen), findsOneWidget);
      expect(find.text(AppLinks.contactEmail), findsOneWidget);
      expect(find.text(AppLinks.contactPhone), findsOneWidget);
    });

    testWidgets('Activity Manager rows navigate to expected routes',
        (tester) async {
      await tester.pumpWidget(
        GetMaterialApp(
            initialRoute: '/activity_manager', getPages: testPages()),
      );

      await tester.tap(find.text('Activities'));
      await tester.pumpAndSettle();
      expect(find.text('ACTIVITIES'), findsOneWidget);

      Get.back();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Supplements'));
      await tester.pumpAndSettle();
      expect(find.text('SUPPLEMENTS'), findsOneWidget);

      Get.back();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Goals'));
      await tester.pumpAndSettle();
      expect(find.text('GOALS'), findsOneWidget);
    });
  });

  group('Notification settings screens', () {
    testWidgets('toggling All Notifications off dims and disables group rows',
        (tester) async {
      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: '/notification_settings',
          getPages: testPages(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(AppSwitch));
      await tester.pumpAndSettle();

      final opacity = tester.widget<Opacity>(find.byType(Opacity));
      expect(opacity.opacity, 0.4);

      await tester.tap(find.text('To-do List'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(NotificationGroupScreen), findsNothing);

      await tester.tap(find.byType(AppSwitch));
      await tester.pumpAndSettle();

      await tester.tap(find.text('To-do List'));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationGroupScreen), findsOneWidget);
    });

    testWidgets('checking an item in group screen persists it', (tester) async {
      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: '/notification_settings/todo',
          getPages: testPages(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('General progress notification'));
      await tester.pumpAndSettle();

      final saved = await tester.runAsync(
        () => NotificationSettingsRepository().load(),
      );
      expect(saved!.generalProgress, isFalse);

      final freshController = NotificationSettingsController();
      Get.replace<NotificationSettingsController>(freshController);
      await tester.pumpAndSettle();
      expect(freshController.settings.value.generalProgress, isFalse);
    });

    testWidgets('Reports group uses Reports as screen title', (tester) async {
      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: '/notification_settings/reports',
          getPages: testPages(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Reports'), findsOneWidget);
      expect(find.text('Daily Reports'), findsOneWidget);
      expect(find.text('Monthly Reports'), findsOneWidget);
    });
  });

  group('Small screen layout (320x568)', () {
    testWidgets('all settings screens render without overflow', (tester) async {
      useScreenSize(tester, const Size(320, 568));
      Get.put(NotificationSettingsController(), permanent: true);

      for (final screen in const [
        SettingScreen(),
        ActivityManagerScreen(),
        ContactUsScreen(),
        NotificationSettingsScreen(),
        NotificationGroupScreen(group: NotificationGroup.todo),
      ]) {
        await tester.pumpWidget(GetMaterialApp(home: screen));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  });
}
