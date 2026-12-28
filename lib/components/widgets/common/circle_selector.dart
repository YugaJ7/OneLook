import 'package:flutter/material.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/components/widgets/common/horizontal_options.dart';
import 'package:onelook/constants/app_color.dart';

/// The numbers 1 to 10 as round buttons.
class CircleSelector extends StatelessWidget {
  final int selectedIndex;
  final void Function(int index) onSelect;

  const CircleSelector({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  static const _count = 10;

  @override
  Widget build(BuildContext context) => HorizontalOptions(
      children: [for (int i = 0; i < _count; i++) _buildNumber(i)]);

  Widget _buildNumber(int index) {
    final isSelected = index == selectedIndex;
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        onTap: () => onSelect(index),
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.lilacPetalsDark,
            border: Border.all(
                color: isSelected
                    ? AppColors.purplePlum
                    : AppColors.lilacPetalsDark),
          ),
          child: Text(
            '${index + 1}',
            style: TextStyles.withColor(
                    textcolor:
                        isSelected ? AppColors.deepBlue : AppColors.darkGrey)
                .headline3,
          ),
        ),
      ),
    );
  }
}
