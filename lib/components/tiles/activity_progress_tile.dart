import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/data/utils/progress.dart';

/// A planned activity with how much of it was done today.
class ActivityProgressTile extends StatelessWidget {
  final ActivityProgress progress;

  const ActivityProgressTile({super.key, required this.progress});

  void _start() => Get.toNamed('/timer', arguments: progress.activity.form);

  String? get _timeSpent {
    if (!progress.isStarted) return null;
    final spent = formatDuration(progress.elapsed);
    if (progress.isDone) return spent;
    return '$spent of ${formatDuration(progress.activity.plannedDuration)}';
  }

  @override
  Widget build(BuildContext context) {
    final activity = progress.activity;
    return AppTile(
      title: activity.kind.title,
      subtitle: _timeSpent,
      leading: Image.asset('assets/icons/${activity.kind.icon}.png',
          color: AppColors.violet),
      trailing: progress.isStarted && !progress.isDone
          ? ProgressRing(value: progress.value)
          : CheckCircle(
              checked: progress.isDone,
              semanticLabel: '${activity.form} done',
            ),
      action: progress.isDone
          ? null
          : AppSmallButton(
              label:
                  progress.isStarted ? 'Continue exercise' : 'Start exercise',
              onPressed: _start,
            ),
    );
  }
}
