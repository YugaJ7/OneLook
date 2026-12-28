import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/hydration/hydration_controller.dart';
import 'package:onelook/data/models/water_intake.dart';
import 'package:onelook/data/utils/number_label.dart';
import 'package:onelook/data/utils/progress.dart';
import 'package:onelook/data/utils/time_formatter.dart';

/// Today's hydration progress, quick-add buttons, and drink log.
class HydrationScreen extends StatelessWidget {
  HydrationScreen({super.key});

  final HydrationController controller = Get.find();

  static const _quickAmounts = [150, 250, 330, 500];

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const TopNav(title: 'Hydration'),
              Expanded(
                child: Obx(() {
                  final progress = controller.tracker.hydration;
                  if (progress == null) {
                    return controller.tracker.hasLoaded
                        ? _buildEmpty(context)
                        : _buildMessage(controller.tracker.emptyMessage(''));
                  }
                  return _buildContent(
                    context,
                    progress,
                    controller.tracker.todayWater,
                  );
                }),
              ),
            ],
          ),
        ),
      );

  Widget _buildMessage(String message) => Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext2,
        ),
      );

  Widget _buildEmpty(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24, bottomSpace(context)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                const SizedBox(height: 24),
                Image.asset('assets/icons/drops.png',
                    width: 64, height: 64, color: AppColors.violet),
                const SizedBox(height: 20),
                Text(
                  'Set a daily water target and reminders to stay hydrated.',
                  textAlign: TextAlign.center,
                  style: TextStyles.withColor(textcolor: AppColors.darkGrey)
                      .bodytext2,
                ),
              ],
            ),
            AppButton(
              label: 'Set up hydration',
              onPressed: () => Get.toNamed('/hydration_plan'),
            ),
          ],
        ),
      );

  Widget _buildContent(BuildContext context, HydrationProgress progress,
          List<WaterIntake> drinks) =>
      Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
              children: [
                _buildSummary(progress),
                const SizedBox(height: 24),
                _buildQuickAdd(),
                const SizedBox(height: 28),
                Text('Today',
                    style: TextStyles.withColor(textcolor: AppColors.deepBlue)
                        .headline3),
                const SizedBox(height: 12),
                if (drinks.isEmpty)
                  Text(
                    'Nothing logged yet.',
                    style: TextStyles.withColor(textcolor: AppColors.darkGrey)
                        .bodytext2,
                  )
                else
                  for (final intake in drinks) _buildDrinkRow(intake),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24, 12, 24, bottomSpace(context)),
            child: AppButton(
              label: 'Edit plan',
              variant: AppButtonVariant.secondary,
              icon: AppButtonIcon.none,
              onPressed: () => Get.toNamed('/hydration_plan'),
            ),
          ),
        ],
      );

  Widget _buildSummary(HydrationProgress progress) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.lilacPetals,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            ProgressRing(value: progress.value, size: 108),
            const SizedBox(height: 16),
            Text(
              '${formatThousands(progress.currentMl)} / '
              '${formatThousands(progress.plan.targetMl)} ml',
              textAlign: TextAlign.center,
              style:
                  TextStyles.withColor(textcolor: AppColors.deepBlue).headline2,
            ),
            const SizedBox(height: 4),
            Text(
              progress.isDone
                  ? 'Goal reached'
                  : '${formatThousands(progress.remainingMl)} ml to go',
              textAlign: TextAlign.center,
              style:
                  TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext2,
            ),
          ],
        ),
      );

  Widget _buildQuickAdd() => Wrap(
        spacing: 8,
        runSpacing: 4,
        alignment: WrapAlignment.center,
        children: [
          for (final ml in _quickAmounts)
            AppSmallButton(
              label: '+$ml ml',
              onPressed: () => controller.add(ml),
            ),
        ],
      );

  Widget _buildDrinkRow(WaterIntake intake) => Container(
        constraints: const BoxConstraints(minHeight: 56),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.lightGrey)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${formatThousands(intake.amountMl)} ml',
                    style: TextStyles.withColor(textcolor: AppColors.deepBlue)
                        .bodytext2Bold,
                  ),
                  Text(
                    TimeFormatter.toAmPm(
                        intake.takenAt.hour, intake.takenAt.minute),
                    style: TextStyles.withColor(textcolor: AppColors.darkGrey)
                        .bodytext3,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Delete',
              onPressed: () => controller.remove(intake),
              icon: const AppIcon('bin', color: AppColors.purplePlum),
            ),
          ],
        ),
      );
}
