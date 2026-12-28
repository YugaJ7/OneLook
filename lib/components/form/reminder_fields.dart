import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/components/widgets/common/reminder_toggle_row.dart';
import 'package:onelook/constants/app_color.dart';

/// The "Set Reminder" part that ends every form.
class ReminderFields extends StatelessWidget {
  final RxBool before;
  final RxBool after;

  const ReminderFields({super.key, required this.before, required this.after});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Set Reminder',
                style: TextStyles.withColor(textcolor: AppColors.deepBlue)
                    .headline2),
            ReminderToggleRow(
                label: 'Before the scheduled time', value: before),
            ReminderToggleRow(label: 'After exceeding the time', value: after),
          ],
        ),
      );
}
