import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/components/widgets/common/fill_scroll_view.dart';
import 'package:onelook/constants/app_color.dart';

/// Layout of the sign-in and account forms: a big title and fields at the top,
/// buttons at the bottom.
class AuthPage extends StatelessWidget {
  final String title;
  final List<Widget> fields;
  final List<Widget> actions;

  /// How far the touch area of the last action reaches below its text.
  final double overlap;

  const AuthPage({
    super.key,
    required this.title,
    required this.fields,
    required this.actions,
    this.overlap = 0,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.white,
        body: AutofillGroup(
          child: Padding(
            padding: EdgeInsets.only(top: topInset(context)),
            child: FillScrollView(
              top: [
                const SizedBox(height: 36),
                Center(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyles.withColor(textcolor: AppColors.deepBlue)
                          .headline1,
                      textScaler: titleScaler(context),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ...fields,
                const SizedBox(height: 32),
              ],
              bottom: [
                ...actions,
                SizedBox(height: bottomSpace(context) - overlap)
              ],
            ),
          ),
        ),
      );
}

/// "Already have an account? Log in"
class AuthSwitch extends StatelessWidget {
  final String question;
  final String label;
  final String route;

  const AuthSwitch(
      {super.key,
      required this.question,
      required this.label,
      required this.route});

  /// The text is 18 px high, the button 48.
  static const overlap = 15.0;

  @override
  Widget build(BuildContext context) => Center(
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(question,
                style: TextStyles.withColor(textcolor: AppColors.deepBlue)
                    .bodytext3),
            TextButton(
              onPressed: () => Get.offNamed(route),
              style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 4)),
              child: Text(label,
                  style: TextStyles.withColor(textcolor: AppColors.purplePlum)
                      .bodytext3),
            ),
          ],
        ),
      );
}
