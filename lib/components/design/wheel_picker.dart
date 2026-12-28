import 'package:flutter/material.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';

/// Which half of a two-wheel picker this is; [only] when it stands alone.
enum WheelSide { left, right, only }

/// A scroll wheel for choosing one of [itemCount] values.
class WheelPicker extends StatefulWidget {
  final int itemCount;
  final String Function(int index) labelBuilder;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final double width;
  final WheelSide side;

  const WheelPicker({
    super.key,
    required this.itemCount,
    required this.labelBuilder,
    required this.selectedIndex,
    required this.onChanged,
    this.width = 214,
    this.side = WheelSide.only,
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

  BorderRadius _rounded(double radius) {
    final corner = Radius.circular(radius);
    return BorderRadius.horizontal(
      left: widget.side == WheelSide.right ? Radius.zero : corner,
      right: widget.side == WheelSide.left ? Radius.zero : corner,
    );
  }

  @override
  Widget build(BuildContext context) => Container(
        width: widget.width,
        height: 206,
        decoration: BoxDecoration(
          color: AppColors.lilacPetals,
          borderRadius: _rounded(20),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 50,
              margin: EdgeInsets.only(
                left: widget.side == WheelSide.right ? 0 : 12,
                right: widget.side == WheelSide.left ? 0 : 12,
              ),
              decoration: BoxDecoration(
                color: AppColors.violetLight,
                borderRadius: _rounded(12),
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
