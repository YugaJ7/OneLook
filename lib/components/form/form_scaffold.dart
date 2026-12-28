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

  const FormScaffold({
    super.key,
    required this.title,
    this.stepLabel,
    required this.children,
    required this.actions,
    required this.isSaving,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.white,
        body: BlockWhileSaving(
          isSaving: isSaving,
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildTop(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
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

  Widget _buildTop() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: stepLabel == null
                      ? const SizedBox()
                      : Text(stepLabel!,
                          style: TextStyles.withColor(
                                  textcolor: AppColors.purplePlum)
                              .headline3),
                ),
                const CloseIconButton(),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
            child: Center(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyles.withColor(textcolor: AppColors.deepBlue)
                      .headline1,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: children),
          ),
        ],
      );
}
