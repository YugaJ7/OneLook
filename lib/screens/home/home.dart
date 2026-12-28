import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/page_insets.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/components/tiles/activity_progress_tile.dart';
import 'package:onelook/components/tiles/dose_tile.dart';
import 'package:onelook/components/tiles/goal_progress_tile.dart';
import 'package:onelook/components/tiles/health_card.dart';
import 'package:onelook/components/tiles/hydration_tile.dart';
import 'package:onelook/components/widgets/dialog/task_category_dialog.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/home/home.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';
import 'package:onelook/controllers/hydration/hydration_controller.dart';
import 'package:onelook/controllers/progress/progress_controller.dart';
import 'package:onelook/data/models/health_metric.dart';

class HomeScreen extends StatelessWidget {
  final HomeScreenController controller = Get.find();
  HomeScreen({super.key});

  static final _title = TextStyles.withColor(textcolor: AppColors.deepBlue);

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.lilacPetals,
        body: Padding(
          padding: EdgeInsets.only(top: topInset(context) - 4),
          child: RefreshIndicator(
            color: AppColors.purplePlum,
            onRefresh: controller.tracker.refreshAll,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                _buildHeader(),
                _buildGreeting(context),
                _buildSectionHeader(
                  title: 'Health stats',
                  icon: 'assets/ui/calendar.svg',
                  action: 'Weekly',
                  onTap: () => Get.find<NavbarController>()
                      .changeIndex(NavbarController.progressTab),
                ),
                _buildStats(),
                const SizedBox(height: 33),
                _buildSectionHeader(
                  title: 'To-do list',
                  icon: 'assets/icons/add.svg',
                  action: 'Add task',
                  onTap: () => TaskCategoryDialog.show(context),
                ),
                Obx(_buildTasks),
              ],
            ),
          ),
        ),
      );

  Widget _buildHeader() => Padding(
        padding: const EdgeInsets.only(left: 28, right: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SvgPicture.asset('assets/logosmall.svg', width: 40, height: 40),
            Material(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(10),
              clipBehavior: Clip.antiAlias,
              child: IconButton(
                tooltip: 'Notifications',
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => Get.toNamed('/notifications'),
                icon: Obx(() => Badge(
                      isLabelVisible: controller.inbox.items.isNotEmpty,
                      backgroundColor: AppColors.purplePlum,
                      smallSize: 8,
                      child: SvgPicture.asset('assets/notification.svg'),
                    )),
              ),
            ),
          ],
        ),
      );

  Widget _buildGreeting(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 33),
        child: Obx(() {
          final name = controller.userController.userName.trim();
          return Text(name.isEmpty ? 'Hi!' : 'Hi ${name.split(' ').first}!',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textScaler: titleScaler(context),
              style: _title.headline1);
        }),
      );

  Widget _buildSectionHeader({
    required String title,
    required String icon,
    required String action,
    required VoidCallback onTap,
  }) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 19, 1),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 7),
                child: Text(title, style: _title.headline2),
              ),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              onPressed: onTap,
              icon: SvgPicture.asset(icon, width: 16, height: 16),
              label: Text(action,
                  style: TextStyles.withColor(textcolor: AppColors.purplePlum)
                      .bodytext3),
            ),
          ],
        ),
      );

  Widget _buildStats() => SizedBox(
        height: 160,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: HealthMetric.values.length,
          separatorBuilder: (_, __) => const SizedBox(width: 16),
          itemBuilder: (_, index) {
            final metric = HealthMetric.values[index];
            return Obx(() => HealthCard(
                  metric: metric,
                  reading: controller.tracker.latestReading(metric),
                  onTap: () => _openDetails(metric),
                ));
          },
        ),
      );

  // The card shows the latest reading, so not a week chosen earlier.
  void _openDetails(HealthMetric metric) {
    if (Get.isRegistered<ProgressController>()) {
      Get.find<ProgressController>().showCurrentWeek();
    }
    Get.toNamed('/health_details', arguments: metric);
  }

  HydrationController get _hydration =>
      Get.isRegistered<HydrationController>()
          ? Get.find<HydrationController>()
          : Get.put(HydrationController());

  Widget _buildTasks() {
    final tracker = controller.tracker;
    final activities = tracker.todayActivities;
    final hydration = tracker.hydration;
    final tiles = <Widget>[
      if (hydration != null)
        HydrationTile(
          progress: hydration,
          onAdd: () => _hydration.addGlass(),
        ),
      for (final activity in activities.where((a) => !a.isDone))
        ActivityProgressTile(progress: activity),
      for (final dose in controller.todayDoses)
        DoseTile(dose: dose, onToggle: () => controller.toggleDoseCheck(dose)),
      for (final activity in activities.where((a) => a.isDone))
        ActivityProgressTile(progress: activity),
      for (final goal in tracker.goalProgressList)
        GoalProgressTile(progress: goal),
    ];
    if (tiles.isEmpty) return _buildEmpty(tracker.isLoading);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(children: [
        if (tracker.loadError.value) _buildMessage(_loadErrorText),
        for (final tile in tiles)
          Padding(padding: const EdgeInsets.only(bottom: 12), child: tile),
      ]),
    );
  }

  static const _loadErrorText =
      "Some of your data couldn't be loaded. Pull down to try again.";

  Widget _buildEmpty(bool isLoading) => isLoading
      ? const Padding(
          padding: EdgeInsets.all(32),
          child: Center(
              child: CircularProgressIndicator(color: AppColors.purplePlum)),
        )
      : _buildMessage(controller.tracker.loadError.value
          ? _loadErrorText
          : 'Nothing planned for today. Add an activity or a supplement to get started.');

  Widget _buildMessage(String text) => Padding(
        padding: const EdgeInsets.all(24),
        child: Text(text,
            textAlign: TextAlign.center,
            style:
                TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext2),
      );
}
