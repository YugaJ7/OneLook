import 'package:flutter/material.dart';
import 'package:onelook/components/design/app_icon.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';

/// Something the user logged, with a button that deletes it.
class LogEntryRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onDelete;

  const LogEntryRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 56),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.lightGrey)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyles.withColor(textcolor: AppColors.deepBlue)
                        .bodytext2Bold,
                  ),
                  Text(
                    subtitle,
                    style: TextStyles.withColor(textcolor: AppColors.darkGrey)
                        .bodytext3,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Delete',
              onPressed: onDelete,
              icon: const AppIcon('bin', color: AppColors.purplePlum),
            ),
          ],
        ),
      );
}
