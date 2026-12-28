import 'package:flutter/material.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';

/// One step of a numbered list.
class NumberedRow extends StatelessWidget {
  final int number;
  final String text;
  final Widget? trailing;

  const NumberedRow(
      {super.key, required this.number, required this.text, this.trailing});

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.withColor(textcolor: AppColors.deepBlue);
    return Container(
      constraints: const BoxConstraints(minHeight: 72),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.lightGrey))),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.lilacPetalsDark,
            child: Text('$number', style: styles.headline3),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: styles.bodytext3Bold)),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
  }
}
