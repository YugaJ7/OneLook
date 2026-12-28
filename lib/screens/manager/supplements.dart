import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/screens/manager/manager_list.dart';

class SupplementsScreen extends StatelessWidget {
  const SupplementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tracker = Get.find<TrackerController>();
    return Obx(() => ManagerList(
          title: 'Supplements',
          heading: 'Your supplements',
          emptyText: "You haven't added any supplements yet.",
          addLabel: 'Add Supplement',
          onAdd: () => Get.toNamed('/add_supplement'),
          tiles: [
            for (final supplement in tracker.supplements)
              ManagerTile(
                title: supplement.name,
                subtitle: supplement.endDate.isBefore(tracker.now.value)
                    ? 'Finished'
                    : null,
                icon: supplement.form,
                onEdit: () =>
                    Get.toNamed('/add_supplement', arguments: supplement),
              ),
          ],
        ));
  }
}
