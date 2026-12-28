import 'package:flutter/material.dart';
import 'package:onelook/components/design/app_icon.dart';

/// The grey rounded cross that closes a full-screen flow.
class CloseIconButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const CloseIconButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: 'Close',
        padding: const EdgeInsets.all(4),
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        onPressed: onPressed ?? () => Navigator.maybePop(context),
        icon: const AppIcon('close', size: 40),
      );
}

/// The space above a title, with a [CloseIconButton] in the corner. The button
/// starts slightly above it, level with the bottom of the status bar.
class CloseHeader extends StatelessWidget {
  final double height;
  final VoidCallback? onClose;
  final Widget? leading;

  const CloseHeader(
      {super.key, required this.height, this.onClose, this.leading});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (leading != null) Positioned(left: 26, top: -3, child: leading!),
            Positioned(
                right: 20, top: -8, child: CloseIconButton(onPressed: onClose)),
          ],
        ),
      );
}
