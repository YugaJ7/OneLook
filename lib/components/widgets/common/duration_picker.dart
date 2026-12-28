import 'package:flutter/material.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';

/// Hour and minute wheels side by side.
class DurationPicker extends StatefulWidget {
  final int initialHour;
  final int initialMinute;
  final void Function(int hour, int minute) onChanged;

  /// Whether this picks a time of day, where the wheels go round and round.
  final bool isClock;

  const DurationPicker({
    super.key,
    required this.initialHour,
    required this.initialMinute,
    required this.onChanged,
    this.isClock = false,
  });

  @override
  State<DurationPicker> createState() => _DurationPickerState();
}

class _DurationPickerState extends State<DurationPicker> {
  late int _hour = widget.initialHour;
  late int _minute = widget.initialMinute;

  static String _label(int index) => index.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) => Center(
        child: SizedBox(
          width: 214,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      label: 'Hours',
                      child: WheelPicker(
                        loops: widget.isClock,
                        side: WheelSide.left,
                        labelPadding: const EdgeInsets.only(left: 46),
                        itemCount: 24,
                        labelBuilder: _label,
                        selectedIndex: _hour,
                        onChanged: (hour) {
                          setState(() => _hour = hour);
                          widget.onChanged(_hour, _minute);
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: Semantics(
                      label: 'Minutes',
                      child: WheelPicker(
                        loops: widget.isClock,
                        side: WheelSide.right,
                        labelPadding: const EdgeInsets.only(right: 45),
                        itemCount: 60,
                        labelBuilder: _label,
                        selectedIndex: _minute,
                        onChanged: (minute) {
                          setState(() => _minute = minute);
                          widget.onChanged(_hour, _minute);
                        },
                      ),
                    ),
                  ),
                ],
              ),
              Text(':',
                  style: TextStyles.withColor(textcolor: AppColors.deepBlue)
                      .headline2),
            ],
          ),
        ),
      );
}
