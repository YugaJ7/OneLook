import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/settings/notification_settings_controller.dart';
import 'package:onelook/data/models/notification_settings.dart';

enum NotificationGroup { todo, goals, reports }

class NotificationGroupScreen extends StatelessWidget {
  final NotificationGroup group;

  const NotificationGroupScreen({super.key, required this.group});

  String get _title => switch (group) {
        NotificationGroup.todo => 'To-do List',
        NotificationGroup.goals => 'Goals',
        NotificationGroup.reports => 'Reports',
      };

  List<_NotificationOption> _options(NotificationSettings current) =>
      switch (group) {
        NotificationGroup.todo => [
            _NotificationOption(
              title: 'General progress notification',
              description:
                  'Twice a day to remind you what tasks await you on a specific day',
              value: current.generalProgress,
              update: (v) => current.copyWith(generalProgress: v),
            ),
            _NotificationOption(
              title: 'Unfinished activity notification',
              description:
                  'Additional push message to remind you of unfinished activity',
              value: current.unfinishedActivity,
              update: (v) => current.copyWith(unfinishedActivity: v),
            ),
          ],
        NotificationGroup.goals => [
            _NotificationOption(
              title: 'Daily Goal progress',
              description: 'Twice a day to remind you current Goal completion',
              value: current.dailyGoalProgress,
              update: (v) => current.copyWith(dailyGoalProgress: v),
            ),
            _NotificationOption(
              title: 'Completion notification',
              description: 'When the Goal has been achieved',
              value: current.goalCompletion,
              update: (v) => current.copyWith(goalCompletion: v),
            ),
          ],
        NotificationGroup.reports => [
            _NotificationOption(
              title: 'Daily Reports',
              description: 'When the Report is ready to check',
              value: current.dailyReports,
              update: (v) => current.copyWith(dailyReports: v),
            ),
            _NotificationOption(
              title: 'Monthly Reports',
              description: 'When the Report is ready to check',
              value: current.monthlyReports,
              update: (v) => current.copyWith(monthlyReports: v),
            ),
          ],
      };

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NotificationSettingsController>();

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            TopNav(title: _title),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Obx(() {
                  final current = controller.settings.value;
                  final items = _options(current);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (int i = 0; i < items.length; i++) ...[
                        if (i > 0) const SizedBox(height: 20),
                        _NotificationItem(
                          title: items[i].title,
                          description: items[i].description,
                          checked: items[i].value,
                          onChanged: (next) =>
                              controller.change(items[i].update(next)),
                        ),
                      ],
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

class _NotificationOption {
  final String title;
  final String description;
  final bool value;
  final NotificationSettings Function(bool) update;

  const _NotificationOption({
    required this.title,
    required this.description,
    required this.value,
    required this.update,
  });
}

class _NotificationItem extends StatelessWidget {
  final String title;
  final String description;
  final bool checked;
  final ValueChanged<bool> onChanged;

  const _NotificationItem({
    required this.title,
    required this.description,
    required this.checked,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => onChanged(!checked),
            child: Container(
              constraints: const BoxConstraints(minHeight: 72),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.lightGrey),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyles.withColor(textcolor: AppColors.deepBlue)
                          .headline3,
                    ),
                  ),
                  const SizedBox(width: 12),
                  CheckCircle(
                    size: 24,
                    checked: checked,
                    semanticLabel: title,
                    onChanged: onChanged,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            constraints: const BoxConstraints(minHeight: 42),
            child: Text(
              description,
              style: TextStyles.withColor(textcolor: AppColors.darkGrey)
                  .bodytext2,
            ),
          ),
        ],
      );
}
