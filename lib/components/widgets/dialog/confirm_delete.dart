import 'package:flutter/material.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';

/// Asks whether to delete [name]. False when dismissed.
Future<bool> confirmDelete(BuildContext context, String name) async {
  final isConfirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      backgroundColor: AppColors.white,
      title: Text('Delete $name?',
          style: TextStyles.withColor(textcolor: AppColors.deepBlue).headline2),
      content: Text("You can't undo this.",
          style: TextStyles.withColor(textcolor: AppColors.coldGrey).bodytext2),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Keep'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete', style: TextStyle(color: AppColors.alert)),
        ),
      ],
    ),
  );
  return isConfirmed ?? false;
}
