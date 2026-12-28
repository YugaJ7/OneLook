import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/tracker_controller.dart';

/// Layout of the Activities, Supplements and Goals lists.
class ManagerList extends StatelessWidget {
  final String title;
  final String heading;
  final String emptyText;
  final List<Widget> tiles;
  final Widget? suggestions;
  final String addLabel;
  final VoidCallback onAdd;

  const ManagerList({
    super.key,
    required this.title,
    required this.heading,
    required this.emptyText,
    required this.tiles,
    this.suggestions,
    required this.addLabel,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.withColor(textcolor: AppColors.deepBlue);
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            TopNav(title: title),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                        minHeight: max(0, constraints.maxHeight - 40)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildList(styles),
                        if (suggestions != null) _buildSuggestions(styles),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24, 20, 24, bottomSpace(context)),
              child: AppButton(
                label: addLabel,
                variant: AppButtonVariant.secondary,
                icon: AppButtonIcon.add,
                onPressed: onAdd,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(TextStyles styles) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(heading, style: styles.headline3),
          const SizedBox(height: 20),
          if (tiles.isEmpty)
            Obx(() => Text(
                Get.find<TrackerController>().emptyMessage(emptyText),
                style: TextStyles.withColor(textcolor: AppColors.darkGrey)
                    .bodytext2)),
          for (final tile in tiles)
            Padding(padding: const EdgeInsets.only(bottom: 12), child: tile),
        ],
      );

  Widget _buildSuggestions(TextStyles styles) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          Text('You can also try:', style: styles.headline3),
          const SizedBox(height: 12),
          suggestions!,
        ],
      );
}

/// One entry of a [ManagerList], which opens its edit form.
class ManagerTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String icon;
  final VoidCallback onEdit;

  const ManagerTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) => AppTile(
        title: title,
        subtitle: subtitle,
        leading: Image.asset('assets/icons/$icon.png', color: AppColors.violet),
        trailing: const AppIcon('edit'),
        onTap: onEdit,
      );
}
