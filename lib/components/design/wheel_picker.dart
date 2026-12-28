import 'package:flutter/material.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';

/// A scroll wheel for choosing one of [itemCount] values.
class WheelPicker extends StatefulWidget {
  final int itemCount;
  final String Function(int index) labelBuilder;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final double width;

  const WheelPicker({
    super.key,
    required this.itemCount,
    required this.labelBuilder,
    required this.selectedIndex,
    required this.onChanged,
    this.width = 214,
  });

  @override
  State<WheelPicker> createState() => _WheelPickerState();
}

class _WheelPickerState extends State<WheelPicker> {
  late int _index = widget.selectedIndex;
  late final _controller = FixedExtentScrollController(initialItem: _index);

  @override
  void didUpdateWidget(WheelPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex == _index) return;
    _index = widget.selectedIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.jumpToItem(_index);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(int index) {
    setState(() => _index = index);
    widget.onChanged(index);
  }

  @override
  Widget build(BuildContext context) => Container(
        width: widget.width,
        height: 206,
        decoration: BoxDecoration(
          color: AppColors.lilacPetals,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 50,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.violetLight,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            ListWheelScrollView.useDelegate(
              controller: _controller,
              itemExtent: 42,
              diameterRatio: 2.5,
              physics: const FixedExtentScrollPhysics(),
              onSelectedItemChanged: _select,
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: widget.itemCount,
                builder: (_, index) => Center(child: _buildLabel(index)),
              ),
            ),
          ],
        ),
      );

  Widget _buildLabel(int index) => Text(
        widget.labelBuilder(index),
        style: index == _index
            ? TextStyles.withColor(textcolor: AppColors.deepBlue).headline2
            : TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext1,
      );
}
