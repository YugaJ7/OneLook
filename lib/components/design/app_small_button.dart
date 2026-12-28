import 'package:flutter/material.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';

/// The compact pill button, outlined unless [filled].
class AppSmallButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool filled;

  const AppSmallButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 32),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          tapTargetSize: MaterialTapTargetSize.padded,
          visualDensity: VisualDensity.standard,
          foregroundColor: filled ? AppColors.white : AppColors.purplePlum,
          backgroundColor: filled ? AppColors.purplePlum : null,
          disabledForegroundColor: AppColors.dustGrey,
          side: BorderSide(
              color: onPressed == null
                  ? AppColors.lightGrey
                  : AppColors.purplePlum),
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(20))),
          // The colour comes from the button, so it follows its state.
          textStyle: TextStyles.buttontext2.copyWith(inherit: true),
        ),
        child: Text(label),
      );
}
