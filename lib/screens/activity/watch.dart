import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/services/health_source.dart';
import 'package:onelook/screens/manager/changes_saved.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';
import 'package:url_launcher/url_launcher.dart';

/// Whether steps and vital signs reach the app.
class WatchScreen extends StatelessWidget {
  const WatchScreen({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
        final isLinked =
            Get.find<TrackerController>().healthLink.value == HealthLink.linked;
        void goHome() => goToTab(NavbarController.homeTab);
        return ResultScreen(
          illustration: isLinked ? 'confirmation' : 'watch',
          title: isLinked
              ? 'Your Watch is\nsynchronized'
              : 'Your Watch is not\nsynchronized!',
          buttonLabel: isLinked ? 'Back to Home' : 'How to fix',
          onPressed: isLinked ? goHome : () => Get.toNamed('/watch_help'),
          onClose: Get.back,
        );
      });
}

class WatchHelpScreen extends StatelessWidget {
  const WatchHelpScreen({super.key});

  static final _helpUri =
      Uri.parse('https://support.google.com/android/answer/12201227');

  String get _store => GetPlatform.isIOS ? 'Apple Health' : 'Health Connect';

  // Asks for access first; the settings are for when that isn't possible.
  Future<void> _connect() async {
    final tracker = Get.find<TrackerController>();
    if (await tracker.linkHealth() == HealthLink.linked) {
      Get.back();
      return;
    }
    if (await tracker.health.openSettings()) return;
    Get.snackbar('Not available', "$_store isn't available on this device.");
  }

  Future<void> _openHelp() async {
    if (await launchUrl(_helpUri, mode: LaunchMode.externalApplication)) return;
    Get.snackbar('Error', "Couldn't open the website.");
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Align(
                    alignment: Alignment.centerRight, child: CloseIconButton()),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  children: [
                    Text('How to synchronize your Watch',
                        style:
                            TextStyles.withColor(textcolor: AppColors.deepBlue)
                                .headline1),
                    const SizedBox(height: 32),
                    const NumberedRow(
                        number: 1, text: 'Make sure the watch is turned on'),
                    const NumberedRow(
                        number: 2, text: 'Check your Bluetooth Settings'),
                    NumberedRow(
                        number: 3,
                        text:
                            "Let your watch's app share its data with $_store"),
                    NumberedRow(
                      number: 4,
                      text: 'Find help online',
                      trailing: IconButton(
                        tooltip: 'Open the help page',
                        onPressed: _openHelp,
                        icon: const AppIcon('link'),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                child: AppButton(label: 'Go to Settings', onPressed: _connect),
              ),
            ],
          ),
        ),
      );
}
