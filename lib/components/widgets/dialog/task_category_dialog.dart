import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/tracker_controller.dart';

/// Asks what kind of task to add, and opens its form.
class TaskCategoryDialog extends StatelessWidget {
  const TaskCategoryDialog({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
        context: context,
        barrierColor: AppColors.purplePlum.withAlpha(178),
        builder: (_) => const TaskCategoryDialog(),
      );

  // Until the data is there, the user may have a plan already.
  static bool get _needsHydrationPlan {
    if (!Get.isRegistered<TrackerController>()) return true;
    final tracker = Get.find<TrackerController>();
    return tracker.hasLoaded && tracker.hydrationPlan == null;
  }

  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const CloseIconButton(),
              const SizedBox(height: 4),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.fromLTRB(16, 40, 16, 40),
                child: Column(
                  children: [
                    Text('Choose task category',
                        textAlign: TextAlign.center,
                        style:
                            TextStyles.withColor(textcolor: AppColors.deepBlue)
                                .headline2),
                    const SizedBox(height: 20),
                    _buildOption('Activity', '/add_activity'),
                    const SizedBox(height: 20),
                    _buildOption('Supplement', '/add_supplement'),
                    const SizedBox(height: 20),
                    _buildOption(
                      'Hydration',
                      _needsHydrationPlan ? '/hydration_plan' : '/hydration',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildOption(String label, String route) => AppButton(
        label: label,
        variant: AppButtonVariant.secondary,
        icon: AppButtonIcon.none,
        onPressed: () => Get.offNamed(route),
      );
}
