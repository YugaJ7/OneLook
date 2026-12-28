import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/data/utils/progress.dart';

/// A goal with a bar from nothing to its target.
class GoalProgressTile extends StatelessWidget {
  final GoalProgress progress;

  const GoalProgressTile({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final goal = progress.goal;
    final isUnknown = progress.current == null;
    return AppTile(
      title: goal.title,
      leading: Image.asset('assets/icons/${goal.kind.icon}.png',
          color: AppColors.violet),
      onTap: isUnknown ? () => Get.toNamed('/watch') : null,
      footer: isUnknown
          ? Text('Link your phone or watch to count your steps',
              style: TextStyles.withColor(textcolor: AppColors.purplePlum)
                  .bodytext3)
          : _buildBar(),
    );
  }

  Widget _buildBar() {
    final styles = TextStyles.withColor(textcolor: AppColors.darkGrey);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(formatThousands(progress.current!),
                  style: styles.bodytext3Bold),
              Text(
                  '${formatThousands(progress.goal.target)} ${progress.goal.kind.unit}',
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
            semanticsLabel: progress.goal.title,
          ),
        ],
      ),
    );
  }
}
