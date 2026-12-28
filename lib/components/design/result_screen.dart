import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:onelook/components/design/app_button.dart';
import 'package:onelook/components/design/close_icon_button.dart';
import 'package:onelook/components/design/page_insets.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';

/// Full-screen outcome of a flow: an illustration, a message and one action.
class ResultScreen extends StatelessWidget {
  final String illustration;
  final String title;
  final String buttonLabel;
  final VoidCallback onPressed;
  final VoidCallback? onClose;
  final Widget? details;

  const ResultScreen({
    super.key,
    required this.illustration,
    required this.title,
    required this.buttonLabel,
    required this.onPressed,
    this.onClose,
    this.details,
  });

  static const _illustrationSize = 300.0;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.white,
        body: Column(
          children: [
            SizedBox(height: closeHeaderInset(context)),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: _buildContent(
                      context,
                      (constraints.maxHeight * .45)
                          .clamp(160.0, _illustrationSize)),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24, 20, 24, bottomSpace(context)),
              child: AppButton(label: buttonLabel, onPressed: onPressed),
            ),
          ],
        ),
      );

  Widget _buildContent(BuildContext context, double illustrationSize) {
    // The illustration starts next to the close button; its corners are empty.
    final space = details == null ? 66.0 : 36.0;
    return Column(
      children: [
        if (onClose == null)
          SizedBox(height: space + 8)
        else
          CloseHeader(height: space, onClose: onClose),
        ExcludeSemantics(
          child: SvgPicture.asset(
            'assets/illustrations/$illustration.svg',
            height: illustrationSize,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style:
                TextStyles.withColor(textcolor: AppColors.deepBlue).headline2,
          ),
        ),
        if (details != null)
          Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              child: details!),
      ],
    );
  }
}
