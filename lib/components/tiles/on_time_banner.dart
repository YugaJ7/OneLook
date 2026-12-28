import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/notifications/reminder_controller.dart';

/// Offers to let reminders come at the minute, as long as Android may delay
/// them.
class OnTimeBanner extends StatelessWidget {
  const OnTimeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final reminders = Get.find<ReminderController>();
    final styles = TextStyles.withColor(textcolor: AppColors.deepBlue);
    return Obx(() => reminders.isOnTime.value
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('On-time reminders', style: styles.headline3),
                const SizedBox(height: 4),
                Text(
                  'Android may deliver reminders late to save battery. Allow '
                  'exact alarms to get them at the minute.',
                  style: TextStyles.withColor(textcolor: AppColors.darkGrey)
                      .bodytext2,
                ),
                const SizedBox(height: 8),
                AppSmallButton(
                    label: 'Allow', onPressed: reminders.requestOnTime),
              ],
            ),
          ));
  }
}
