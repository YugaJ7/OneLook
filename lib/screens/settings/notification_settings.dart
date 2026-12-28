import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/tiles/on_time_banner.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/notifications/reminder_controller.dart';
import 'package:onelook/controllers/settings/notification_settings_controller.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NotificationSettingsController>();

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            const TopNav(title: 'Notification Settings'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Obx(() {
                  final current = controller.settings.value;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      MenuRow(
                        title: 'All Notifications',
                        trailing: AppSwitch(
                          value: current.isEnabled,
                          semanticLabel: 'All Notifications',
                          onChanged: (value) => controller.change(
                            current.copyWith(isEnabled: value),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      Opacity(
                        opacity: current.isEnabled ? 1.0 : 0.4,
                        child: IgnorePointer(
                          ignoring: !current.isEnabled,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              MenuRow(
                                title: 'To-do List',
                                trailing: const AppIcon(
                                  'arrow_right',
                                  color: AppColors.purplePlum,
                                ),
                                onTap: () =>
                                    Get.toNamed('/notification_settings/todo'),
                              ),
                              MenuRow(
                                title: 'Goals',
                                trailing: const AppIcon(
                                  'arrow_right',
                                  color: AppColors.purplePlum,
                                ),
                                onTap: () =>
                                    Get.toNamed('/notification_settings/goals'),
                              ),
                              MenuRow(
                                title: 'Reports',
                                trailing: const AppIcon(
                                  'arrow_right',
                                  color: AppColors.purplePlum,
                                ),
                                onTap: () => Get.toNamed(
                                    '/notification_settings/reports'),
                              ),
                              if (Get.isRegistered<ReminderController>())
                                const OnTimeBanner(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
