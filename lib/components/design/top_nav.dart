import 'package:flutter/material.dart';
import 'package:onelook/components/design/app_icon.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';

/// Screen header: a back arrow and the title.
class TopNav extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final bool showBack;

  const TopNav(
      {super.key, required this.title, this.onBack, this.showBack = true});

  @override
  Widget build(BuildContext context) => Padding(
        // The button's touch area reaches 12 px past the arrow on each side.
        padding: EdgeInsets.only(
            left: showBack ? 12 : 24, right: 24, top: 16, bottom: 8),
        child: Row(
          children: [
            if (showBack)
              IconButton(
                tooltip: 'Back',
                onPressed: onBack ?? () => Navigator.maybePop(context),
                icon: const AppIcon('arrow_left', color: AppColors.purplePlum),
              ),
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                alignment: Alignment.centerLeft,
                child: Semantics(
                  header: true,
                  child: Text(title,
                      style:
                          TextStyles.withColor(textcolor: AppColors.deepBlue)
                              .headline3),
                ),
              ),
            ),
          ],
        ),
      );
}
