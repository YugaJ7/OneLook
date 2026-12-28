import 'package:flutter/material.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';

/// One option of a single-choice row, such as "Daily" or "Before meal".
class ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            // 32 px pill inside a 48 px touch area.
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Container(
              constraints: const BoxConstraints(minHeight: 32),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.lilacPetalsDark,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: selected
                        ? AppColors.purplePlum
                        : AppColors.lilacPetalsDark),
              ),
              child: Text(
                label,
                style: TextStyles.withColor(
                        textcolor:
                            selected ? AppColors.deepBlue : AppColors.darkGrey)
                    .bodytext3Bold,
              ),
            ),
          ),
        ),
      );
}
