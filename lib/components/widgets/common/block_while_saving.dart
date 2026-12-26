import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Ignores taps on [child] while saving. Otherwise a sheet opened during a slow
/// save would be closed in place of the screen once the save finishes.
class BlockWhileSaving extends StatelessWidget {
  final RxBool isSaving;
  final Widget child;

  const BlockWhileSaving(
      {super.key, required this.isSaving, required this.child});

  @override
  Widget build(BuildContext context) =>
      Obx(() => AbsorbPointer(absorbing: isSaving.value, child: child));
}
