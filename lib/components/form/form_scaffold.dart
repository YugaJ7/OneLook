import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/components/widgets/common/block_while_saving.dart';
import 'package:onelook/constants/app_color.dart';

/// Layout of the add and edit forms: close button, big title, fields and
/// buttons. The buttons stay at the bottom when the fields are short.
class FormScaffold extends StatelessWidget {
  final String title;
  final String? stepLabel;
  final List<Widget> children;
  final List<Widget> actions;
  final RxBool isSaving;

  /// Off for forms that have a Cancel button instead.
  final bool showClose;

  const FormScaffold({
    super.key,
    required this.title,
    this.stepLabel,
    required this.children,
    required this.actions,
    required this.isSaving,
    this.showClose = true,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.white,
        body: BlockWhileSaving(
          isSaving: isSaving,
          child: Padding(
            padding: EdgeInsets.only(top: closeHeaderInset(context)),
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildTop(context),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                            24, 20, 24, bottomSpace(context)),
                        child: Column(children: actions),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _buildTop(BuildContext context) {
    final styles = TextStyles.withColor(textcolor: AppColors.deepBlue);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showClose)
          CloseHeader(
            height: stepLabel == null ? 52 : 36,
            leading: stepLabel == null
                ? null
                : Text(stepLabel!,
                    style: TextStyles.withColor(textcolor: AppColors.purplePlum)
                        .headline3),
          )
        else
          const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Semantics(
            header: true,
            child: Text(title,
                textAlign: TextAlign.center,
                textScaler: titleScaler(context),
                style: styles.headline1),
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: children),
        ),
      ],
    );
  }
}
