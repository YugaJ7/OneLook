import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';
import 'package:onelook/controllers/notifications/inbox_controller.dart';
import 'package:onelook/data/utils/inbox.dart';
import 'package:onelook/screens/manager/changes_saved.dart';

/// The inbox. Swiping an entry to the left deletes it.
class NotificationsScreen extends StatelessWidget {
  final InboxController controller = Get.find();

  NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Column(
            children: [
              const TopNav(title: 'Notifications'),
              Expanded(
                child: Obx(() {
                  final items = controller.items;
                  if (items.isEmpty) return _buildEmpty();
                  return ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: [
                      for (final item in items)
                        _InboxTile(
                          key: ValueKey(item.id),
                          item: item,
                          onDelete: () => controller.dismiss(item),
                        ),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      );

  Widget _buildEmpty() => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text("You're all caught up.",
              style: TextStyles.withColor(textcolor: AppColors.darkGrey)
                  .bodytext2),
        ),
      );
}

class _InboxTile extends StatelessWidget {
  final InboxItem item;
  final VoidCallback onDelete;

  const _InboxTile({super.key, required this.item, required this.onDelete});

  Widget get _icon => switch (item.kind) {
        InboxKind.goal => const AppIcon('check'),
        InboxKind.dose => const AppIcon('pills', color: AppColors.violet),
        InboxKind.water => Image.asset('assets/icons/drops.png',
            width: 24, height: 24, color: AppColors.violet),
        InboxKind.report => const AppIcon('report', color: AppColors.violet),
        InboxKind.activity => const AppIcon('steps', color: AppColors.violet),
      };

  void _open() => goToTab(switch (item.kind) {
        InboxKind.goal ||
        InboxKind.dose ||
        InboxKind.water =>
          NavbarController.homeTab,
        InboxKind.report => NavbarController.progressTab,
        InboxKind.activity => NavbarController.activityTab,
      });

  @override
  Widget build(BuildContext context) => Semantics(
        customSemanticsActions: {
          const CustomSemanticsAction(label: 'Delete'): onDelete,
        },
        child: Dismissible(
          key: ValueKey(item.id),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => onDelete(),
          background: const Align(
            alignment: Alignment.centerRight,
            child: CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.alertLight,
              child: AppIcon('bin', color: AppColors.alert),
            ),
          ),
          child: InkWell(
            onTap: _open,
            child: Container(
              constraints: const BoxConstraints(minHeight: 72),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: const BoxDecoration(
                  border:
                      Border(bottom: BorderSide(color: AppColors.lightGrey))),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.lilacPetalsDark,
                    child: _icon,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(item.text,
                        style:
                            TextStyles.withColor(textcolor: AppColors.deepBlue)
                                .bodytext3Bold),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
