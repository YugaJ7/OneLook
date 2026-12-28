import 'package:flutter/material.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/components/widgets/common/duration_picker.dart';

class CustomTimeBottomSheet extends StatefulWidget {
  final int initialHour;
  final int initialMinute;
  final void Function(int hour, int minute) onConfirm;

  const CustomTimeBottomSheet({
    super.key,
    required this.initialHour,
    required this.initialMinute,
    required this.onConfirm,
  });

  @override
  State<CustomTimeBottomSheet> createState() => _CustomTimeBottomSheetState();
}

class _CustomTimeBottomSheetState extends State<CustomTimeBottomSheet> {
  late int selectedHour;
  late int selectedMinute;

  @override
  void initState() {
    super.initState();
    selectedHour = widget.initialHour;
    selectedMinute = widget.initialMinute;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
          child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Add time",
                  style: TextStyles.withColor(textcolor: AppColors.deepBlue)
                      .headline3),
              IconButton(
                tooltip: 'Confirm time',
                onPressed: () {
                  widget.onConfirm(selectedHour, selectedMinute);
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.check,
                    color: AppColors.deepBlue, size: 28),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DurationPicker(
            isClock: true,
            initialHour: selectedHour,
            initialMinute: selectedMinute,
            onChanged: (h, m) {
              selectedHour = h;
              selectedMinute = m;
            },
          ),
        ],
      )),
    );
  }
}
