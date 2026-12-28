import 'package:flutter/material.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/widgets/bottomsheet/time_sheet.dart';
import 'package:onelook/components/widgets/common/form_option_tile.dart';
import 'package:onelook/data/models/activity_model.dart';

/// Morning, Afternoon, Evening and Night, or an exact time.
class TimeOfDayField extends StatelessWidget {
  static const _icons = {
    'Morning': 'sunrise',
    'Afternoon': 'afternoon',
    'Evening': 'sunset',
    'Night': 'night',
  };

  /// One of the four labels, or null when a custom time is selected.
  final String? selected;
  final String? customLabel;
  final int customMinutes;
  final ValueChanged<String> onSelect;
  final void Function(int hour, int minute) onCustomTime;

  const TimeOfDayField({
    super.key,
    required this.selected,
    required this.customLabel,
    this.customMinutes = 0,
    required this.onSelect,
    required this.onCustomTime,
  });

  Future<void> _pickTime(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => CustomTimeBottomSheet(
          initialHour: customMinutes ~/ 60,
          initialMinute: customMinutes % 60,
          onConfirm: onCustomTime,
        ),
      );

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final label in ActivityModel.presetMinutes.keys)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: FormOptionTile(
                      icon: _icons[label]!,
                      label: label,
                      selected: label == selected,
                      onTap: () => onSelect(label),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          AppSmallButton(
            label: customLabel ?? 'Add custom time',
            filled: customLabel != null,
            onPressed: () => _pickTime(context),
          ),
        ],
      );
}
