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
  final EdgeInsets labelPadding;

  /// Whether the first value follows the last one, like on a clock.
  final bool loops;

  const WheelPicker({
    super.key,
    required this.itemCount,
    required this.labelBuilder,
    required this.selectedIndex,
    required this.onChanged,
    this.width = 214,
    this.side = WheelSide.only,
    this.labelPadding = EdgeInsets.zero,
    this.loops = false,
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
      if (!mounted) return;
      final item = _controller.selectedItem;
      _controller.jumpToItem(item - item % widget.itemCount + _index);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(int item) {
    final index = item % widget.itemCount;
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
              itemExtent: _itemExtent,
              diameterRatio: 100,
              physics: const FixedExtentScrollPhysics(),
              onSelectedItemChanged: _select,
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: widget.loops ? null : widget.itemCount,
                builder: (_, item) => _buildItem(item),
              ),
            ),
          ],
        ),
      );

  static const _itemExtent = 41.0;

  // The selected value has more space around it than the others.
  static const _extraSpace = 8.0;

  /// Position relative to the middle of the wheel, in items.
  double _distance(int item) =>
      _controller.hasClients && _controller.position.haveDimensions
          ? item - _controller.offset / _itemExtent
          : (item - _index).toDouble();

  Widget _buildItem(int item) => AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final distance = _distance(item);
          final closeness = (1 - (distance.abs() - 1).abs()).clamp(0.0, 1.0);
          return Transform.translate(
            offset: Offset(0, distance.sign * closeness * _extraSpace),
            child: Padding(
              padding: widget.labelPadding,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(widget.labelBuilder(item % widget.itemCount),
                      style: _styleAt(distance.abs())),
                ),
              ),
            ),
          );
        },
      );

  static TextStyle _styleAt(double distance) => switch (distance) {
        < .5 => TextStyles.withColor(textcolor: AppColors.deepBlue).headline2,
        < 1.5 => TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext1,
        _ => TextStyles.withColor(textcolor: AppColors.dustGrey).bodytext3,
      };
}
