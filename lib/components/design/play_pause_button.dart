import 'package:flutter/material.dart';
import 'package:onelook/components/design/app_icon.dart';
import 'package:onelook/constants/app_color.dart';

/// The big round button that pauses and resumes a running activity.
class PlayPauseButton extends StatelessWidget {
  final bool isPlaying;
  final VoidCallback onPressed;

  const PlayPauseButton(
      {super.key, required this.isPlaying, required this.onPressed});

  @override
  Widget build(BuildContext context) => Tooltip(
        message: isPlaying ? 'Pause' : 'Play',
        child: Container(
          width: 104,
          height: 104,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              shape: BoxShape.circle, color: AppColors.violet.withAlpha(77)),
          child: Material(
            color: AppColors.purplePlum,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: Center(
                child: AppIcon(isPlaying ? 'pause' : 'play',
                    color: AppColors.white),
              ),
            ),
          ),
        ),
      );
}
