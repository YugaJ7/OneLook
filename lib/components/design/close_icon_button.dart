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
