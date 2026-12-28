import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/data/utils/number_label.dart';
import 'package:onelook/data/utils/progress.dart';

/// Today's hydration progress on Home, with a one-tap "+" button.
class HydrationTile extends StatelessWidget {
  final HydrationProgress progress;
  final VoidCallback onAdd;

  const HydrationTile({
    super.key,
    required this.progress,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) => AppTile(
        title: 'Hydration',
        leading: const Icon(Icons.water_drop_outlined,
            color: AppColors.violet, size: 32),
        trailing: IconButton(
          tooltip: 'Add ${progress.plan.glassMl} ml',
          onPressed: onAdd,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.lilacPetalsDark,
            foregroundColor: AppColors.purplePlum,
            minimumSize: const Size.square(48),
          ),
          icon: const Icon(Icons.add),
        ),
        onTap: () => Get.toNamed('/hydration'),
        footer: _buildBar(),
      );

  Widget _buildBar() {
    final styles = TextStyles.withColor(textcolor: AppColors.darkGrey);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text('${formatThousands(progress.currentMl)} ml',
                  style: styles.bodytext3Bold),
              Text('${formatThousands(progress.plan.targetMl)} ml',
                  style: styles.bodytext3),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: progress.value,
            minHeight: 6,
            borderRadius: BorderRadius.circular(4),
            color: AppColors.turquoise,
            backgroundColor: AppColors.lightGrey,
            semanticsLabel: 'Hydration',
          ),
        ],
      ),
    );
  }
}
