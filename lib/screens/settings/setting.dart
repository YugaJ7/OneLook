import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/constants/app_links.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';
import 'package:onelook/screens/manager/changes_saved.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingScreen extends StatelessWidget {
  final Widget? footer;

  const SettingScreen({super.key, this.footer});

  Future<void> _openExternalLink(String url) async {
    try {
      final launched = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        Get.snackbar('Error', "Couldn't open the link.");
      }
    } catch (_) {
      Get.snackbar('Error', "Couldn't open the link.");
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Column(
            children: [
              TopNav(
                  title: 'Settings',
                  onBack: () => goToTab(NavbarController.homeTab)),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      MenuRow(
                        title: 'Activity Manager',
                        leading: Image.asset(
                          'assets/settings/manager.png',
                          width: 24,
                          height: 24,
                        ),
                        onTap: () => Get.toNamed('/activity_manager'),
                      ),
                      MenuRow(
                        title: 'Notification Settings',
                        leading: Image.asset(
                          'assets/settings/notification.png',
                          width: 24,
                          height: 24,
                        ),
                        onTap: () => Get.toNamed('/notification_settings'),
                      ),
                      MenuRow(
                        title: 'Personal Data',
                        leading: Image.asset(
                          'assets/settings/user.png',
                          width: 24,
                          height: 24,
                        ),
                        onTap: () => Get.toNamed('/personal_data'),
                      ),
                      MenuRow(
                        title: 'Support',
                        leading: Image.asset(
                          'assets/settings/support.png',
                          width: 24,
                          height: 24,
                        ),
                        trailing: const AppIcon('link'),
                        onTap: () => _openExternalLink(AppLinks.support),
                      ),
                      // TODO: Show again once AppLinks has the real contact details.
                      // MenuRow(
                      //   title: 'Contact Us',
                      //   leading: Image.asset(
                      //     'assets/settings/contact.png',
                      //     width: 24,
                      //     height: 24,
                      //   ),
                      //   onTap: () => Get.toNamed('/contact_us'),
                      // ),
                      MenuRow(
                        title: 'Privacy Policy',
                        leading: Image.asset(
                          'assets/settings/policy.png',
                          width: 24,
                          height: 24,
                        ),
                        trailing: const AppIcon('link'),
                        onTap: () => _openExternalLink(AppLinks.privacyPolicy),
                      ),
                      if (footer != null) ...[
                        const SizedBox(height: 24),
                        footer!,
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
