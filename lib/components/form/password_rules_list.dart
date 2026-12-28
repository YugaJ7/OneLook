import 'package:flutter/material.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/data/utils/password_rules.dart';

/// Shows which rules the password in [controller] meets, while it's typed.
class PasswordRulesList extends StatelessWidget {
  final TextEditingController controller;

  const PasswordRulesList({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: controller,
        builder: (_, value, __) => Column(
          children: [
            for (final rule in PasswordRule.values)
              _buildRule(rule, rule.isMetBy(value.text.trim())),
          ],
        ),
      );

  Widget _buildRule(PasswordRule rule, bool isMet) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Semantics(
          checked: isMet,
          child: Row(
            children: [
              AppIcon(isMet ? 'check' : 'no_data',
                  size: 16, color: isMet ? null : AppColors.alert),
              const SizedBox(width: 8),
              Expanded(
                child: Text(rule.label,
                    style: TextStyles.withColor(textcolor: AppColors.darkGrey)
                        .bodytext3),
              ),
            ],
          ),
        ),
      );
}
