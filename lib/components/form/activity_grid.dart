import 'package:flutter/material.dart';
import 'package:onelook/components/widgets/common/activity_option_tile.dart';
import 'package:onelook/data/models/activity_kind.dart';

/// All kinds of activity as round tiles, four to a row.
class ActivityGrid extends StatelessWidget {
  final String selected;
  final ValueChanged<ActivityKind> onSelect;
  final List<ActivityKind> kinds;

  const ActivityGrid({
    super.key,
    this.selected = '',
    required this.onSelect,
    this.kinds = ActivityKind.all,
  });

  static const _tileWidth = 66.0;
  static const _minGap = 8.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final perRow =
              ((width + _minGap) / (_tileWidth + _minGap)).floor().clamp(1, 4);
          final gap =
              perRow == 1 ? 0.0 : (width - perRow * _tileWidth) / (perRow - 1);
          return Wrap(
            // Rounding must not push the last tile to the next row.
            spacing: gap - .01,
            runSpacing: 20,
            children: [
              for (final kind in kinds)
                SizedBox(
                  width: _tileWidth,
                  child: ActivityOptionTile(
                    icon: kind.icon,
                    label: kind.label,
                    selected: kind.label == selected,
                    onTap: () => onSelect(kind),
                  ),
                ),
            ],
          );
        },
      );
}
