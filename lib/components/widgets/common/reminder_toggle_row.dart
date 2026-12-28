import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';

class ReminderToggleRow extends StatelessWidget {
  final String label;
  final RxBool value;

  const ReminderToggleRow({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) => Obx(() => MenuRow(
        title: label,
        onTap: value.toggle,
        trailing: CheckCircle(checked: value.value, size: 24),
      ));
}
