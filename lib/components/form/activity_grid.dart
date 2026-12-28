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

  static const _tileWidth = 70.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final perRow =
              (constraints.maxWidth / _tileWidth).floor().clamp(1, 4);
          return Wrap(
            runSpacing: 20,
            children: [
              for (final kind in kinds)
                SizedBox(
                  width: constraints.maxWidth / perRow,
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
