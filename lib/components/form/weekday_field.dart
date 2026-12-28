import 'package:flutter/material.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/data/utils/weekdays.dart';

/// Seven round toggles for choosing days of the week, Monday to Sunday.
class WeekdayField extends StatelessWidget {
  final List<int> selected;
  final ValueChanged<List<int>> onChanged;

  const WeekdayField({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  static const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _fullNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  void _toggle(int day) {
    final isSelected = selected.contains(day);
    if (isSelected && selected.length <= 1) return;
    final next = isSelected
        ? selected.where((d) => d != day).toList()
        : [...selected, day];
    next.sort();
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (int i = 0; i < allWeekdays.length; i++)
                Expanded(
                  child: _DayToggle(
                    letter: _letters[i],
                    semanticLabel: _fullNames[i],
                    selected: selected.contains(allWeekdays[i]),
                    onTap: () => _toggle(allWeekdays[i]),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            weekdaysLabel(selected),
            style:
                TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext3,
          ),
        ],
      );
}

class _DayToggle extends StatelessWidget {
  final String letter;
  final String semanticLabel;
  final bool selected;
  final VoidCallback onTap;

  const _DayToggle({
    required this.letter,
    required this.semanticLabel,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: semanticLabel,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 40,
                    maxHeight: 40,
                  ),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected
                            ? AppColors.purplePlum
                            : AppColors.lilacPetalsDark,
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            letter,
                            style: TextStyles.withColor(
                              textcolor: selected
                                  ? AppColors.white
                                  : AppColors.darkGrey,
                            ).bodytext3Bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
