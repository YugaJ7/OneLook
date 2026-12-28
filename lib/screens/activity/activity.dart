import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/form/activity_grid.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/components/tiles/activity_progress_tile.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/models/activity_kind.dart';
import 'package:onelook/screens/manager/changes_saved.dart';

/// Today's activities, and a way to start any other.
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  static final _styles = TextStyles.withColor(textcolor: AppColors.deepBlue);

  Future<void> _startActivity(BuildContext context) async {
    final kind = await showModalBottomSheet<ActivityKind>(
      context: context,
      backgroundColor: AppColors.white,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Choose your activity', style: _styles.headline2),
              const SizedBox(height: 20),
              ActivityGrid(
                kinds: ActivityKind.all,
                onSelect: (kind) => Navigator.pop(context, kind),
              ),
            ],
          ),
        ),
      ),
    );
    if (kind != null) Get.toNamed('/timer', arguments: kind.label);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              TopNav(
                  title: 'Activities',
                  onBack: () => goToTab(NavbarController.homeTab)),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.violetLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: AppButton(
                        label: 'Start activity now',
                        height: 60,
                        onPressed: () => _startActivity(context),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text("Today's summary", style: _styles.headline3),
                    const SizedBox(height: 16),
                    Obx(_buildSummary),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildSummary() {
    final tracker = Get.find<TrackerController>();
    final activities = tracker.todayActivities;
    if (activities.isEmpty) {
      return Text(
          tracker.emptyMessage(
              'Nothing planned yet. Start an activity, or plan one in the Activity manager.'),
          style: TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext2);
    }
    return Column(children: [
      for (final activity in activities)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ActivityProgressTile(progress: activity),
        ),
    ]);
  }
}
