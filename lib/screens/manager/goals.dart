import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/utils/progress.dart';
import 'package:onelook/screens/manager/manager_list.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tracker = Get.find<TrackerController>();
    return Obx(() => ManagerList(
          title: 'Goals',
          heading: 'Your goals',
          emptyText: "You haven't set any goals yet.",
          addLabel: 'Add Goal',
          onAdd: () => Get.toNamed('/add_goal'),
          tiles: [
            for (final goal in tracker.goals)
              ManagerTile(
                title: goal.title,
                subtitle: '${formatThousands(goal.target)} ${goal.kind.unit}',
                icon: goal.kind.icon,
                onEdit: () => Get.toNamed('/edit_goal', arguments: goal),
              ),
          ],
        ));
  }
}
