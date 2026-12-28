import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/activity/floating_shapes.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/activity/timer_controller.dart';
import 'package:onelook/data/utils/progress.dart';

/// Times an activity. Breath training also gets a rhythm and a time bar.
class TimerScreen extends StatelessWidget {
  final TimerController controller = Get.find();

  TimerScreen({super.key});

  static final _styles = TextStyles.withColor(textcolor: AppColors.deepBlue);

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) controller.finish();
        },
        child: Scaffold(
          backgroundColor: AppColors.white,
          body: Stack(
            children: [
              Positioned.fill(
                  child: FloatingShapes(isBreathing: controller.isBreathing)),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                  child: Column(
                    children: [
                      _buildTopBar(),
                      Expanded(child: Center(child: _buildClock())),
                      if (controller.isBreathing) _buildTimeBar(),
                      _buildButtons(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildTopBar() => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (controller.isBreathing)
            Obx(() {
              final isOn = controller.isSoundOn.value;
              return IconButton(
                tooltip: isOn ? 'Turn sound off' : 'Turn sound on',
                onPressed: controller.toggleSound,
                icon: Opacity(
                    opacity: isOn ? 1 : .35,
                    child: const AppIcon('sound', size: 32)),
              );
            })
          else
            const SizedBox.shrink(),
          CloseIconButton(onPressed: controller.finish),
        ],
      );

  Widget _buildClock() => FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(() => AnimatedScale(
                  scale: controller.isRunning.value &&
                          controller.isBreathing &&
                          controller.isBreathingIn
                      ? 1.4
                      : 1,
                  duration: const Duration(seconds: 3),
                  curve: Curves.easeInOut,
                  child: Image.asset('assets/icons/${controller.kind.icon}.png',
                      width: 40, height: 40, color: AppColors.purplePlum),
                )),
            const SizedBox(height: 20),
            Text(controller.title, style: _styles.headline3),
            const SizedBox(height: 16),
            Obx(() => Text(formatClock(controller.position.value),
                style: _styles.headline1)),
            if (controller.isBreathing) ...[
              const SizedBox(height: 12),
              Obx(() => Text(
                  !controller.isRunning.value
                      ? 'Paused'
                      : controller.isBreathingIn
                          ? 'Breathe in'
                          : 'Breathe out',
                  style: TextStyles.withColor(textcolor: AppColors.darkGrey)
                      .bodytext2)),
            ],
          ],
        ),
      );

  Widget _buildTimeBar() {
    final style = TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext3;
    final total = controller.total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Obx(() {
        final position = controller.position.value;
        return Row(
          children: [
            Text(formatClock(position), style: style),
            Expanded(
              child: SliderTheme(
                data: const SliderThemeData(
                  trackHeight: 6,
                  activeTrackColor: AppColors.turquoise,
                  inactiveTrackColor: AppColors.lightGrey,
                  thumbColor: AppColors.purplePlum,
                  thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8),
                ),
                child: Slider(
                  value:
                      position.inSeconds.clamp(0, total.inSeconds).toDouble(),
                  max: total.inSeconds.toDouble(),
                  semanticFormatterCallback: (value) =>
                      formatClock(Duration(seconds: value.round())),
                  onChanged: (value) =>
                      controller.seek(Duration(seconds: value.round())),
                ),
              ),
            ),
            Text(formatClock(total), style: style),
          ],
        );
      }),
    );
  }

  Widget _buildButtons() => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (controller.isBreathing)
            _buildSkip('rewind', 'Back 10 seconds', -TimerController.skipStep),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Obx(() => controller.isSaving.value
                ? const SizedBox.square(
                    dimension: 104,
                    child: Center(child: CircularProgressIndicator()))
                : PlayPauseButton(
                    isPlaying: controller.isRunning.value,
                    onPressed: controller.togglePlay,
                  )),
          ),
          if (controller.isBreathing)
            _buildSkip(
                'fast_forward', 'Forward 10 seconds', TimerController.skipStep),
        ],
      );

  Widget _buildSkip(String icon, String label, Duration by) => IconButton(
        tooltip: label,
        onPressed: () => controller.skip(by),
        icon: AppIcon(icon),
      );
}
