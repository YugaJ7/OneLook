import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/form/form_scaffold.dart';
import 'package:onelook/components/form/form_section.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/progress/log_reading_controller.dart';
import 'package:onelook/data/models/health_metric.dart';

class LogReadingScreen extends StatelessWidget {
  LogReadingScreen({super.key});

  final LogReadingController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    final metric = controller.metric;
    return FormScaffold(
      title: 'Log ${metric.title}',
      isSaving: controller.isSaving,
      actions: [
        Obx(() => AppButton(
              label: 'Save reading',
              isLoading: controller.isSaving.value,
              onPressed: controller.submit,
            )),
      ],
      children: [
        if (metric == HealthMetric.ecg)
          _buildEcgSection()
        else if (metric == HealthMetric.bloodPressure) ...[
          _NumberSection(
            title: 'Systolic',
            hint: metric.unit,
            textController: controller.primaryController,
            error: controller.primaryError,
            onChanged: (_) => controller.clearPrimaryError(),
          ),
          _NumberSection(
            title: 'Diastolic',
            hint: metric.unit,
            showDivider: false,
            textController: controller.secondaryController,
            error: controller.secondaryError,
            onChanged: (_) => controller.clearSecondaryError(),
          ),
        ] else
          _NumberSection(
            title: metric.title,
            hint: metric.unit,
            showDivider: false,
            textController: controller.primaryController,
            error: controller.primaryError,
            onChanged: (_) => controller.clearPrimaryError(),
          ),
      ],
    );
  }

  Widget _buildEcgSection() => FormSection(
        title: 'Result',
        showDivider: false,
        child: Obx(() => Wrap(
              spacing: 12,
              children: [
                ChoicePill(
                  label: 'Normal',
                  selected: controller.isEcgNormal.value,
                  onTap: () => controller.isEcgNormal.value = true,
                ),
                ChoicePill(
                  label: 'Irregular',
                  selected: !controller.isEcgNormal.value,
                  onTap: () => controller.isEcgNormal.value = false,
                ),
              ],
            )),
      );
}

class _NumberSection extends StatelessWidget {
  final String title;
  final String hint;
  final bool showDivider;
  final TextEditingController textController;
  final RxnString error;
  final ValueChanged<String> onChanged;

  const _NumberSection({
    required this.title,
    required this.hint,
    this.showDivider = true,
    required this.textController,
    required this.error,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return FormSection(
      title: title,
      hint: hint,
      showDivider: showDivider,
      child: Obx(() {
        final errorText = error.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: textController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: onChanged,
              style:
                  TextStyles.withColor(textcolor: AppColors.deepBlue).bodytext2,
              cursorColor: AppColors.deepBlue,
              decoration: InputDecoration(
                hintText: 'Enter $title',
                hintStyle: TextStyles.withColor(textcolor: AppColors.darkGrey)
                    .bodytext2,
                filled: true,
                fillColor: AppColors.lilacPetals,
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color:
                        errorText == null ? AppColors.violet : AppColors.alert,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: errorText == null
                        ? AppColors.purplePlum
                        : AppColors.alert,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            if (errorText != null) ...[
              const SizedBox(height: 6),
              Text(
                errorText,
                style:
                    TextStyles.withColor(textcolor: AppColors.alert).bodytext3,
              ),
            ],
          ],
        );
      }),
    );
  }
}
