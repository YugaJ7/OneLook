import 'package:get/get.dart';
import 'package:onelook/controllers/settings/notification_settings_controller.dart';
import 'package:onelook/screens/settings/activity_manager.dart';
// import 'package:onelook/screens/settings/contact_us.dart';
import 'package:onelook/screens/settings/notification_group.dart';
import 'package:onelook/screens/settings/notification_settings.dart';

BindingsBuilder _notificationBinding() => BindingsBuilder(() {
      if (!Get.isRegistered<NotificationSettingsController>()) {
        Get.put(NotificationSettingsController(), permanent: true);
      }
    });

final List<GetPage> settingsRoutes = [
  GetPage(
    name: '/activity_manager',
    page: () => const ActivityManagerScreen(),
  ),
  // TODO: Restore together with the row in Settings.
  // GetPage(
  //   name: '/contact_us',
  //   page: () => const ContactUsScreen(),
  // ),
  GetPage(
    name: '/notification_settings',
    page: () => const NotificationSettingsScreen(),
    binding: _notificationBinding(),
  ),
  GetPage(
    name: '/notification_settings/todo',
    page: () => const NotificationGroupScreen(group: NotificationGroup.todo),
    binding: _notificationBinding(),
  ),
  GetPage(
    name: '/notification_settings/goals',
    page: () => const NotificationGroupScreen(group: NotificationGroup.goals),
    binding: _notificationBinding(),
  ),
  GetPage(
    name: '/notification_settings/reports',
    page: () => const NotificationGroupScreen(group: NotificationGroup.reports),
    binding: _notificationBinding(),
  ),
];
