import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/form/activity_grid.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/models/activity_kind.dart';
import 'package:onelook/data/utils/weekdays.dart';
import 'package:onelook/screens/manager/manager_list.dart';

class ActivitiesScreen extends StatelessWidget {
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tracker = Get.find<TrackerController>();
    return Obx(() {
      final planned = {for (final a in tracker.activities) a.form};
      final suggestions = ActivityKind.all
          .where((kind) => !planned.contains(kind.label))
          .take(4)
          .toList();
      return ManagerList(
        title: 'Activities',
        heading: 'Your activities',
        emptyText: "You haven't planned any activities yet.",
        addLabel: 'Add Activity',
        onAdd: () => Get.toNamed('/add_activity'),
        suggestions: suggestions.isEmpty
            ? null
            : ActivityGrid(
                kinds: suggestions,
                onSelect: (kind) =>
                    Get.toNamed('/add_activity', arguments: kind.label),
              ),
        tiles: [
          for (final activity in tracker.activities)
            ManagerTile(
              title: activity.kind.title,
              subtitle: switch (weekdaysLabel(activity.days)) {
                'Every day' => null,
                final label => label,
              },
              icon: activity.kind.icon,
              onEdit: () => Get.toNamed('/add_activity', arguments: activity),
            ),
        ],
      );
    });
  }
}
