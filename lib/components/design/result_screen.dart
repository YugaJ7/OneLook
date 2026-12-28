import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:onelook/components/design/app_button.dart';
import 'package:onelook/components/design/close_icon_button.dart';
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

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                    child: _buildContent(
                        (constraints.maxHeight * .5).clamp(160.0, 300.0)),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                child: AppButton(label: buttonLabel, onPressed: onPressed),
              ),
            ],
          ),
        ),
      );

  Widget _buildContent(double illustrationSize) => Column(
        children: [
          SizedBox(
            height: 48,
            child: onClose == null
                ? null
                : Align(
                    alignment: Alignment.centerRight,
                    child: CloseIconButton(onPressed: onClose),
                  ),
          ),
          ExcludeSemantics(
            child: SvgPicture.asset(
              'assets/illustrations/$illustration.svg',
              height: illustrationSize,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style:
                TextStyles.withColor(textcolor: AppColors.deepBlue).headline2,
          ),
          if (details != null) ...[const SizedBox(height: 24), details!],
        ],
      );
}
