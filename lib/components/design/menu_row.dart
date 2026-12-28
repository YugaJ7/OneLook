import 'package:flutter/material.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';

/// One line of a menu, with a separator underneath.
class MenuRow extends StatelessWidget {
  final String title;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;

  const MenuRow({
    super.key,
    required this.title,
    this.leading,
    this.trailing,
    this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          decoration: showDivider
              ? const BoxDecoration(
                  border:
                      Border(bottom: BorderSide(color: AppColors.lightGrey)))
              : null,
          child: Row(
            children: [
              if (leading != null) ...[
                SizedBox.square(dimension: 24, child: leading),
                const SizedBox(width: 20),
              ],
              Expanded(
                child: Text(title,
                    style: TextStyles.withColor(textcolor: AppColors.deepBlue)
                        .headline3),
              ),
              if (trailing != null) ...[const SizedBox(width: 12), trailing!],
            ],
          ),
        ),
      );
}
