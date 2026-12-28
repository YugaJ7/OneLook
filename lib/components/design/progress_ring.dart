import 'package:flutter/material.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';

/// Small ring showing how much of something is done, from 0 to 1.
class ProgressRing extends StatelessWidget {
  final double value;
  final double size;

  const ProgressRing({super.key, required this.value, this.size = 36});

  @override
  Widget build(BuildContext context) {
    final progress = value.clamp(0.0, 1.0);
    final label = '${(progress * 100).floor()}%';
    return Semantics(
      label: '$label done',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: progress,
              strokeWidth: 3,
              strokeCap: StrokeCap.round,
              color: AppColors.turquoise,
              backgroundColor: AppColors.lightGrey,
            ),
            Padding(
              padding: const EdgeInsets.all(5),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label,
                    style: TextStyles.withColor(textcolor: AppColors.deepBlue)
                        .percentage),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
