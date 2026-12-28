import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/form/activity_grid.dart';
import 'package:onelook/components/form/form_scaffold.dart';
import 'package:onelook/components/form/form_section.dart';
import 'package:onelook/components/form/reminder_fields.dart';
import 'package:onelook/components/form/time_of_day_field.dart';
import 'package:onelook/components/form/weekday_field.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/components/widgets/common/duration_picker.dart';
import 'package:onelook/components/widgets/dialog/confirm_delete.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/home/add_activity.dart';

class AddActivityScreen extends StatelessWidget {
  final AddActivityController controller = Get.find();

  AddActivityScreen({super.key});

  @override
  Widget build(BuildContext context) => FormScaffold(
        title: controller.isEditing ? 'Make changes in' : 'Add Activity',
        isSaving: controller.isSaving,
        actions: _buildActions(context),
        children: [
          if (controller.isEditing)
            _buildHeader(context)
          else
            FormSection(
              title: 'Choose the type of activity',
              gapAbove: 12,
              child: Obx(() => ActivityGrid(
                    selected: controller.selectedForm.value,
                    onSelect: (kind) =>
                        controller.selectedForm.value = kind.label,
                  )),
            ),
          FormSection(
            title: 'Time of day',
            gapBelow: 12,
            child: Obx(() => TimeOfDayField(
                  selected: controller.selectedTimeOption.value,
                  customLabel: controller.customTimeLabel,
                  customMinutes: controller.customMinutes.value,
                  onSelect: (label) =>
                      controller.selectedTimeOption.value = label,
                  onCustomTime: controller.setCustomTime,
                )),
          ),
          FormSection(
            title: 'Days',
            gapBelow: 12,
            child: Obx(() => WeekdayField(
                  selected: controller.days.value,
                  onChanged: (next) => controller.days.value = next,
                )),
          ),
          FormSection(
            title: 'Activity duration',
            hint: '(hours/minutes)',
            showDivider: false,
            gapAbove: 12,
            gapBelow: 40,
            child: DurationPicker(
              initialHour: controller.duration.value.inHours.clamp(0, 23),
              initialMinute: controller.duration.value.inMinutes % 60,
              onChanged: (h, m) =>
                  controller.duration.value = Duration(hours: h, minutes: m),
            ),
          ),
          ReminderFields(
            before: controller.isReminderBeforeTimeChecked,
            after: controller.isReminderAfterTimeChecked,
          ),
        ],
      );

  Widget _buildHeader(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 40),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.lilacPetalsDark,
                      border: Border.all(width: 4, color: AppColors.violet),
                    ),
                    child: Center(
                      child: Image.asset(
                          'assets/icons/${controller.kind.icon}.png',
                          width: 52,
                          height: 52,
                          color: AppColors.purplePlum),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(controller.selectedForm.value,
                      style: TextStyles.withColor(textcolor: AppColors.deepBlue)
                          .headline2),
                ],
              ),
            ),
            Positioned(
              right: -4,
              top: 23,
              child: IconButton(
                tooltip: 'Delete activity',
                icon: const AppIcon('bin', color: AppColors.purplePlum),
                onPressed: () async {
                  if (await confirmDelete(
                      context, controller.selectedForm.value)) {
                    await controller.deleteActivity();
                  }
                },
              ),
            ),
          ],
        ),
      );

  List<Widget> _buildActions(BuildContext context) => [
        Obx(() => AppButton(
              label: controller.isEditing ? 'Confirm changes' : 'Add Activity',
              isLoading: controller.isSaving.value,
              onPressed: controller.submitActivity,
            )),
        if (controller.isEditing) ...[
          const SizedBox(height: 20),
          AppButton(
            label: 'Cancel',
            variant: AppButtonVariant.secondary,
            icon: AppButtonIcon.cancel,
            onPressed: () => Navigator.maybePop(context),
          ),
        ],
      ];
}
