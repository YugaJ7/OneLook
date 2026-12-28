import 'package:flutter/material.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/data/models/today_dose_item.dart';

/// One dose of a supplement that is due today.
class DoseTile extends StatelessWidget {
  final TodayDoseItem dose;
  final VoidCallback onToggle;

  const DoseTile({super.key, required this.dose, required this.onToggle});

  @override
  Widget build(BuildContext context) => AppTile(
        title: dose.name,
        subtitle:
            '${dose.amount} ${dose.form} ${dose.meal.toLowerCase()} at ${dose.time}',
        leading: Image.asset('assets/icons/${dose.form}.png',
            color: AppColors.violet),
        trailing: CheckCircle(
          checked: dose.isChecked,
          semanticLabel: '${dose.name} taken',
          onChanged: (_) => onToggle(),
        ),
      );
}
