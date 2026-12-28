import 'package:flutter/material.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';

/// White card with an icon, a title and optional details.
class AppTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final Widget? footer;
  final VoidCallback? onTap;

  const AppTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.footer,
    this.onTap,
  });

  static const _radius = BorderRadius.all(Radius.circular(10));

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: _radius,
          boxShadow: [
            BoxShadow(
                color: AppColors.tileShadow,
                blurRadius: 40,
                offset: Offset(0, 10))
          ],
        ),
        child: Material(
          color: AppColors.white,
          borderRadius: _radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 72),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (leading != null) ...[
                    SizedBox.square(dimension: 32, child: leading),
                    const SizedBox(width: 16),
                  ],
                  Expanded(child: _buildText()),
                  if (trailing != null) ...[
                    const SizedBox(width: 12),
                    trailing!
                  ],
                ],
              ),
            ),
          ),
        ),
      );

  Widget _buildText() => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyles.withColor(textcolor: AppColors.deepBlue)
                  .headline3),
          if (subtitle != null)
            Text(subtitle!,
                style: TextStyles.withColor(textcolor: AppColors.darkGrey)
                    .bodytext3),
          if (footer != null) footer!,
        ],
      );
}
