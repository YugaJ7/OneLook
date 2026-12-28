import 'package:flutter/material.dart';
import 'package:onelook/constants/app_color.dart';

/// On/off switch with a tick on the thumb while it's on.
class AppSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? semanticLabel;

  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  static const _duration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) => Semantics(
        toggled: value,
        label: semanticLabel,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(!value),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Container(
              width: 54,
              height: 32,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.lilacPetalsDark,
                borderRadius: BorderRadius.circular(16),
              ),
              child: AnimatedAlign(
                duration: _duration,
                curve: Curves.easeOutCubic,
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: AnimatedContainer(
                  duration: _duration,
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: value ? AppColors.purplePlum : AppColors.dustGrey,
                  ),
                  child: value
                      ? const Icon(Icons.check_rounded,
                          size: 16, color: AppColors.white)
                      : null,
                ),
              ),
            ),
          ),
        ),
      );
}
