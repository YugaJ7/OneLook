import 'package:flutter/material.dart';
import 'package:onelook/constants/app_color.dart';

/// Round checkbox. Read-only when [onChanged] is null.
class CheckCircle extends StatelessWidget {
  final bool checked;
  final ValueChanged<bool>? onChanged;
  final double size;
  final String? semanticLabel;

  const CheckCircle({
    super.key,
    required this.checked,
    this.onChanged,
    this.size = 32,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final circle = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .09),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(width: 1.5, color: AppColors.dustGrey),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: checked ? AppColors.turquoise : AppColors.lilacPetalsDark,
        ),
        child: checked
            ? Icon(Icons.check_rounded, size: size / 2, color: AppColors.white)
            : null,
      ),
    );
    return Semantics(
      checked: checked,
      label: semanticLabel,
      child: onChanged == null
          ? circle
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged!(!checked),
              child: SizedBox.square(
                dimension: size < 48 ? 48 : size,
                child: Align(alignment: Alignment.centerRight, child: circle),
              ),
            ),
    );
  }
}
