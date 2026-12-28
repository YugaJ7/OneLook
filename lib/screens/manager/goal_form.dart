import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/form/form_scaffold.dart';
import 'package:onelook/components/form/form_section.dart';
import 'package:onelook/components/form/reminder_fields.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/components/widgets/common/activity_option_tile.dart';
import 'package:onelook/components/widgets/dialog/confirm_delete.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/manager/goal_form_controller.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/data/utils/number_label.dart';

/// First step of adding a goal: what to reach, and how often.
class AddGoalScreen extends StatelessWidget {
  final GoalFormController controller = Get.find();

  AddGoalScreen({super.key});

  @override
  Widget build(BuildContext context) => FormScaffold(
        title: 'Add a Goal',
        stepLabel: '1 of 2',
        isSaving: controller.isSaving,
        actions: [
          ReminderFields(
            before: controller.reminderBefore,
            after: controller.reminderAfter,
          ),
          const SizedBox(height: 20),
          AppButton(label: 'Next', onPressed: controller.next),
        ],
        children: [
          FormSection(
            title: 'Choose the kind of goal',
            gapAbove: 12,
            showDivider: false,
            gapBelow: 40,
            child: Obx(() {
              final selected = controller.kind.value;
              return Wrap(spacing: 16, runSpacing: 12, children: [
                for (final kind in GoalKind.values)
                  ActivityOptionTile(
                    icon: kind.icon,
                    label: kind.label,
                    selected: kind == selected,
                    onTap: () => controller.kind.value = kind,
                  ),
              ]);
            }),
          ),
          FormSection(
            title: 'Time range',
            showDivider: false,
            gapAbove: 0,
            gapBelow: 12,
            child: Obx(() {
              final selected = controller.range.value;
              return Wrap(spacing: 12, children: [
                for (final range in GoalRange.values)
                  ChoicePill(
                    label: range.label,
                    selected: range == selected,
                    onTap: () => controller.range.value = range,
                  ),
              ]);
            }),
          ),
        ],
      );
}

/// Chooses the target: the second step of adding a goal, or editing one.
class GoalTargetScreen extends StatelessWidget {
  final GoalFormController controller = Get.find();

  GoalTargetScreen({super.key});

  String get _adjustTitle =>
      'Adjust your ${controller.range.value.label} ${controller.kind.value.title} Goal';

  @override
  Widget build(BuildContext context) => FormScaffold(
        title: controller.isEditing ? _adjustTitle : 'Add a Goal',
        stepLabel: controller.isEditing ? null : '2 of 2',
        showClose: !controller.isEditing,
        isSaving: controller.isSaving,
        actions: _buildActions(context),
        children: [
          if (controller.isEditing)
            const SizedBox(height: 22)
          else ...[
            Center(
              child: Text(_adjustTitle,
                  textAlign: TextAlign.center,
                  style: TextStyles.withColor(textcolor: AppColors.deepBlue)
                      .headline3),
            ),
            const SizedBox(height: 16),
          ],
          Center(
            child: Obx(() {
              // Higher targets are at the top.
              final last = controller.optionCount - 1;
              return WheelPicker(
                itemCount: controller.optionCount,
                labelBuilder: (i) =>
                    formatThousands(controller.targetAt(last - i)),
                selectedIndex: last - controller.selectedIndex,
                onChanged: (i) => controller.selectTarget(last - i),
              );
            }),
          ),
          if (controller.kind.value != GoalKind.walking)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Center(
                child: Text(controller.kind.value.unit,
                    style: TextStyles.withColor(textcolor: AppColors.darkGrey)
                        .bodytext3),
              ),
            ),
          if (controller.isEditing) ...[
            const SizedBox(height: 12),
            _buildDelete(context),
          ],
        ],
      );

  Widget _buildDelete(BuildContext context) => Center(
        child: TextButton.icon(
          icon: const AppIcon('bin'),
          label: Text('Delete goal',
              style: TextStyles.withColor(textcolor: AppColors.alert)
                  .bodytext3Bold),
          onPressed: () async {
            if (await confirmDelete(context, controller.existing!.title)) {
              await controller.deleteGoal();
            }
          },
        ),
      );

  List<Widget> _buildActions(BuildContext context) => [
        Obx(() => AppButton(
              label: controller.isEditing ? 'Confirm changes' : 'Add Goal',
              isLoading: controller.isSaving.value,
              onPressed: controller.submit,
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
