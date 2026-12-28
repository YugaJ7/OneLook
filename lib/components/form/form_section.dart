import 'package:flutter/material.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';

/// A titled part of a form, separated from the next one by a line.
class FormSection extends StatelessWidget {
  final String title;
  final String? hint;
  final Widget child;
  final bool showDivider;

  /// Smaller when the touch areas in [child] already leave space.
  final double gapAbove;
  final double gapBelow;

  const FormSection({
    super.key,
    required this.title,
    this.hint,
    required this.child,
    this.showDivider = true,
    this.gapAbove = 8,
    this.gapBelow = 20,
  });

  static final _titleStyle =
      TextStyles.withColor(textcolor: AppColors.deepBlue).headline3;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        // The line takes 1 px of the space.
        margin: EdgeInsets.only(bottom: showDivider ? 19 : gapBelow),
        padding: EdgeInsets.only(bottom: showDivider ? gapBelow : 0),
        decoration: showDivider
            ? const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.lightGrey)))
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                text: title,
                style: _titleStyle,
                children: [
                  if (hint != null)
                    TextSpan(
                      text: '  $hint',
                      style: TextStyles.withColor(textcolor: AppColors.darkGrey)
                          .bodytext3,
                    ),
                ],
              ),
              // Keeps the line height the same with and without a hint.
              strutStyle:
                  StrutStyle.fromTextStyle(_titleStyle, forceStrutHeight: true),
            ),
            SizedBox(height: gapAbove),
            child,
          ],
        ),
      );
}
