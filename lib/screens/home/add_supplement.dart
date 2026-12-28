import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/form/form_scaffold.dart';
import 'package:onelook/components/form/form_section.dart';
import 'package:onelook/components/form/reminder_fields.dart';
import 'package:onelook/components/form/time_of_day_field.dart';
import 'package:onelook/components/form/weekday_field.dart';
import 'package:onelook/components/widgets/common/circle_selector.dart';
import 'package:onelook/components/widgets/common/horizontal_options.dart';
import 'package:onelook/components/widgets/common/form_option_tile.dart';
import 'package:onelook/components/widgets/dialog/confirm_delete.dart';
import 'package:onelook/components/widgets/dropdown/dropdown.dart';
import 'package:onelook/components/widgets/textfield/text_field.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/home/add_supplement.dart';
import 'package:onelook/data/models/supplement_model.dart';
import 'package:onelook/data/utils/time_parser.dart';

class AddSupplementScreen extends StatelessWidget {
  final AddSupplementController controller = Get.find();

  AddSupplementScreen({super.key});

  @override
  Widget build(BuildContext context) => FormScaffold(
        title: controller.isEditing ? 'Make changes' : 'Add Supplement',
        isSaving: controller.isSaving,
        actions: _buildActions(context),
        children: [
          FormSection(title: 'Supplement Name', child: _buildName(context)),
          FormSection(
            title: 'Type',
            gapBelow: 12,
            child: Obx(() => Wrap(
                  spacing: 12,
                  children: [
                    ChoicePill(
                      label: 'Supplement',
                      selected: !controller.isMedication.value,
                      onTap: () => controller.isMedication.value = false,
                    ),
                    ChoicePill(
                      label: 'Medication',
                      selected: controller.isMedication.value,
                      onTap: () => controller.isMedication.value = true,
                    ),
                  ],
                )),
          ),
          FormSection(title: 'Supplement Form', child: _buildForms()),
          FormSection(
            title: 'Dosage',
            hint: '(Times a day)',
            showDivider: false,
            child: Obx(() => CircleSelector(
                  selectedIndex: controller.selectedDosageTimes.value - 1,
                  onSelect: (i) => controller.updateDosageCount(i + 1),
                )),
          ),
          FormSection(
            title: 'Dosage',
            hint: '(Per intake)',
            child: Obx(() => CircleSelector(
                  selectedIndex: controller.selectedDosageAmount.value - 1,
                  onSelect: (i) =>
                      controller.selectedDosageAmount.value = i + 1,
                )),
          ),
          FormSection(
            title: 'Frequency',
            showDivider: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomDropdown(
                  label: 'Frequency',
                  options: controller.frequencyOptions,
                  selected: controller.selectedFrequency,
                ),
                Obx(() => controller.selectedFrequency.value ==
                        SupplementModel.customDays
                    ? Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: WeekdayField(
                          selected: controller.days.value,
                          onChanged: (next) => controller.days.value = next,
                        ),
                      )
                    : const SizedBox.shrink()),
              ],
            ),
          ),
          FormSection(
            title: 'Duration',
            showDivider: false,
            child: CustomDropdown(
              label: 'Duration',
              options: controller.durationOptions,
              selected: controller.selectedDuration,
              onChanged: (value) => controller.updateDuration(context, value),
            ),
          ),
          Obx(() => Column(children: [
                for (int i = 0; i < controller.selectedTimeOptions.length; i++)
                  _buildTime(i),
              ])),
          FormSection(
            title: 'Taking with meals',
            showDivider: false,
            gapAbove: 0,
            gapBelow: 12,
            child: _buildMeals(),
          ),
          ReminderFields(
            before: controller.isReminderBeforeTimeChecked,
            after: controller.isReminderAfterTimeChecked,
          ),
        ],
      );

  Widget _buildName(BuildContext context) => Row(
        children: [
          Expanded(
            child: CustomTextField(
              hint: 'Type name of the supplement',
              controller: controller.textController,
            ),
          ),
          if (controller.isEditing)
            IconButton(
              tooltip: 'Delete supplement',
              icon: const AppIcon('bin', color: AppColors.purplePlum),
              onPressed: () async {
                if (await confirmDelete(context, controller.existing!.name)) {
                  await controller.deleteSupplement();
                }
              },
            ),
        ],
      );

  Widget _buildForms() => Obx(() {
        final selected = controller.selectedFormIndex.value;
        return HorizontalOptions(children: [
          for (final (index, form) in controller.supplementForms.indexed)
            FormOptionTile(
              icon: form,
              label: form.capitalizeFirst!,
              selected: index == selected,
              onTap: () => controller.selectedFormIndex.value = index,
            ),
        ]);
      });

  Widget _buildTime(int index) => FormSection(
        title: 'Time of day',
        hint: controller.selectedTimeOptions.length == 1
            ? null
            : '(Dose ${index + 1})',
        gapBelow: 12,
        child: Obx(() {
          final time = controller.selectedTimeOptions[index].value;
          return TimeOfDayField(
            selected: AddSupplementController.presetTimes.keys
                .where((label) =>
                    AddSupplementController.presetTimes[label] == time)
                .firstOrNull,
            customLabel: controller.customTimeLabel(index),
            customMinutes: tryParseMinutesOfDay(time) ?? 0,
            onSelect: (label) => controller.setPresetTime(
                index, AddSupplementController.presetTimes[label]!),
            onCustomTime: (h, m) => controller.setCustomTime(index, h, m),
          );
        }),
      );

  Widget _buildMeals() => Obx(() {
        final selected = controller.selectedMealOption.value;
        return HorizontalOptions(children: [
          for (final meal in controller.mealOptions)
            ChoicePill(
              label: meal == 'During meal' ? 'During the meal' : meal,
              selected: meal == selected,
              onTap: () => controller.selectedMealOption.value = meal,
            ),
        ]);
      });

  List<Widget> _buildActions(BuildContext context) => [
        Obx(() => AppButton(
              label:
                  controller.isEditing ? 'Confirm changes' : 'Add Supplement',
              isLoading: controller.isSaving.value,
              onPressed: controller.submitSupplement,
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
