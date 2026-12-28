import 'package:flutter/material.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';

/// A titled part of a form, separated from the next one by a line.
class FormSection extends StatelessWidget {
  final String title;
  final String? hint;
  final Widget child;
  final bool showDivider;

  const FormSection({
    super.key,
    required this.title,
    this.hint,
    required this.child,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 20),
        padding: EdgeInsets.only(bottom: showDivider ? 20 : 0),
        decoration: showDivider
            ? const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.lightGrey)))
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(TextSpan(
              text: title,
              style:
                  TextStyles.withColor(textcolor: AppColors.deepBlue).headline3,
              children: [
                if (hint != null)
                  TextSpan(
                    text: '  $hint',
                    style: TextStyles.withColor(textcolor: AppColors.darkGrey)
                        .bodytext3,
                  ),
              ],
            )),
            const SizedBox(height: 8),
            child,
          ],
        ),
      );
}
