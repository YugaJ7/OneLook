import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/form/form_scaffold.dart';
import 'package:onelook/components/form/form_section.dart';
import 'package:onelook/components/form/weekday_field.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/components/widgets/bottomsheet/time_sheet.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/hydration/hydration_plan_controller.dart';
import 'package:onelook/data/models/hydration_plan.dart';
import 'package:onelook/data/utils/number_label.dart';
import 'package:onelook/data/utils/time_formatter.dart';

/// Sets up or edits the daily hydration target and reminders.
class HydrationPlanScreen extends StatelessWidget {
  HydrationPlanScreen({super.key});

  final HydrationPlanController controller = Get.find();

  Future<void> _pickTime(
    BuildContext context,
    int currentMinutes,
    void Function(int hour, int minute) onConfirm,
  ) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => CustomTimeBottomSheet(
          initialHour: currentMinutes ~/ 60,
          initialMinute: currentMinutes % 60,
          onConfirm: onConfirm,
        ),
      );

  @override
  Widget build(BuildContext context) => FormScaffold(
        title: 'Hydration plan',
        isSaving: controller.isSaving,
        actions: [
          Obx(() => AppButton(
                label: 'Save plan',
                isLoading: controller.isSaving.value,
                onPressed: controller.submit,
              )),
        ],
        children: [
          FormSection(
            title: 'Daily goal',
            child: Center(
              child: Obx(() => WheelPicker(
                    itemCount: controller.optionCount,
                    labelBuilder: (i) =>
                        '${formatThousands(controller.targetAt(i))} ml',
                    selectedIndex: controller.selectedIndex,
                    onChanged: controller.selectTarget,
                  )),
            ),
          ),
          FormSection(
            title: 'Glass size',
            gapBelow: 12,
            child: Obx(() => Wrap(
                  spacing: 10,
                  children: [
                    for (final ml in HydrationPlan.glassOptions)
                      ChoicePill(
                        label: '$ml ml',
                        selected: controller.glassMl.value == ml,
                        onTap: () => controller.glassMl.value = ml,
                      ),
                  ],
                )),
          ),
          _buildReminderToggle(),
          Obx(() => controller.hasReminders.value
              ? _buildReminderFields(context)
              : const SizedBox.shrink()),
        ],
      );

  Widget _buildReminderToggle() => Container(
        padding: const EdgeInsets.only(bottom: 16),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.lightGrey)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Remind me to drink',
                style: TextStyles.withColor(textcolor: AppColors.deepBlue)
                    .headline3,
              ),
            ),
            const SizedBox(width: 12),
            Obx(() => AppSwitch(
                  value: controller.hasReminders.value,
                  semanticLabel: 'Remind me to drink',
                  onChanged: (v) => controller.hasReminders.value = v,
                )),
          ],
        ),
      );

  Widget _buildReminderFields(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FormSection(
            title: 'Hours',
            gapBelow: 16,
            child: Obx(() => Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _TimePickerButton(
                      label: 'From',
                      minutes: controller.startMinutes.value,
                      onPressed: () => _pickTime(
                        context,
                        controller.startMinutes.value,
                        controller.setStartTime,
                      ),
                    ),
                    _TimePickerButton(
                      label: 'Until',
                      minutes: controller.endMinutes.value,
                      onPressed: () => _pickTime(
                        context,
                        controller.endMinutes.value,
                        controller.setEndTime,
                      ),
                    ),
                  ],
                )),
          ),
          FormSection(
            title: 'Every',
            gapBelow: 12,
            child: Obx(() => Wrap(
                  spacing: 10,
                  children: [
                    for (final interval in HydrationPlan.intervalOptions)
                      ChoicePill(
                        label: HydrationPlanController.intervalLabel(interval),
                        selected: controller.intervalMinutes.value == interval,
                        onTap: () =>
                            controller.intervalMinutes.value = interval,
                      ),
                  ],
                )),
          ),
          FormSection(
            title: 'Days',
            showDivider: false,
            gapBelow: 12,
            child: Obx(() => WeekdayField(
                  selected: controller.days.value,
                  onChanged: (next) => controller.days.value = next,
                )),
          ),
        ],
      );
}

class _TimePickerButton extends StatelessWidget {
  final String label;
  final int minutes;
  final VoidCallback onPressed;

  const _TimePickerButton({
    required this.label,
    required this.minutes,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style:
                TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext3,
          ),
          const SizedBox(height: 4),
          AppSmallButton(
            label: TimeFormatter.toAmPm(minutes ~/ 60, minutes % 60),
            filled: true,
            onPressed: onPressed,
          ),
        ],
      );
}
