import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/activity/timer_controller.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/data/utils/number_label.dart';
import 'package:onelook/data/utils/progress.dart';
import 'package:onelook/screens/manager/changes_saved.dart';

/// Time, steps and calories of the activity that was just saved.
class ActivityResultScreen extends StatelessWidget {
  final SessionResult result;

  const ActivityResultScreen({super.key, required this.result});

  bool get _isBreathing => result.session.kind.isBreathing;

  String get _title {
    final name = _isBreathing ? 'Breath Training' : result.session.form;
    if (!result.isComplete) return 'Your $name\ntime is saved';
    return _isBreathing
        ? 'You have completed\n$name'
        : 'You have finished\n$name';
  }

  void _leave() {
    if (result.achieved.isNotEmpty) {
      Get.offNamed('/goal_achieved', arguments: result.achieved.first);
      return;
    }
    goToTab(
        _isBreathing ? NavbarController.activityTab : NavbarController.homeTab);
  }

  @override
  Widget build(BuildContext context) => ResultScreen(
        illustration: 'success',
        title: _title,
        buttonLabel: _isBreathing ? 'Back to Daily Activities' : 'Back to Home',
        onPressed: _leave,
        onClose: _leave,
        details: _ResultCard(result: result),
      );
}

class _ResultCard extends StatelessWidget {
  final SessionResult result;

  const _ResultCard({required this.result});

  // Only what was measured is listed.
  List<(String, String)> get _rows {
    final session = result.session;
    final before = session.breathRateBefore;
    final after = session.breathRateAfter;
    final steps = session.steps;
    return [
      if (before != null) ('Before', '${before.round()} BrPM'),
      if (after != null) ('After', '${after.round()} BrPM'),
      if (steps != null) ('Steps', formatThousands(steps)),
      if (!session.kind.isBreathing)
        ('Calories (estimate)', formatThousands(session.calories)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.withColor(textcolor: AppColors.deepBlue);
    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.only(top: 16),
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [
              BoxShadow(
                  color: AppColors.tileShadow,
                  blurRadius: 30,
                  offset: Offset(0, 10)),
            ],
          ),
          child: Column(
            children: [
              _buildRow('Time', formatClock(result.session.elapsed),
                  styles.bodytext3Bold, styles.headline2),
              for (final (label, value) in _rows) ...[
                const Divider(color: AppColors.lightGrey, height: 1),
                _buildRow(label, value, styles.bodytext3Bold, styles.headline3),
              ],
            ],
          ),
        ),
        Positioned(
          left: 20,
          child: Image.asset('assets/icons/${result.session.kind.icon}.png',
              width: 40, height: 40, color: AppColors.purplePlum),
        ),
      ],
    );
  }

  Widget _buildRow(
          String label, String value, TextStyle labelStyle, TextStyle style) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(child: Text(label, style: labelStyle)),
            Text(value, style: style),
          ],
        ),
      );
}

class GoalAchievedScreen extends StatelessWidget {
  final Goal goal;

  const GoalAchievedScreen({super.key, required this.goal});

  @override
  Widget build(BuildContext context) => ResultScreen(
        illustration: 'confirmation',
        title: 'You have achieved your\n${goal.kind.title} Goal for today',
        buttonLabel: 'Back to Home',
        onPressed: () => goToTab(NavbarController.homeTab),
        onClose: () => goToTab(NavbarController.homeTab),
      );
}
