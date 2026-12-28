import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/user_controller.dart';

class PersonalDataScreen extends StatelessWidget {
  const PersonalDataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Get.find<UserController>();
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            const TopNav(title: 'Personal Data'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  Obx(() => Column(children: [
                        _buildRow('Full Name', user.userName, '/edit_name'),
                        _buildRow(
                            'E-mail Address', user.userEmail, '/edit_email'),
                      ])),
                  const SizedBox(height: 40),
                  AppButton(
                    label: 'Change Password',
                    variant: AppButtonVariant.secondary,
                    onPressed: () => Get.toNamed('/change_password'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, String route) => InkWell(
        onTap: () => Get.toNamed(route),
        child: Container(
          constraints: const BoxConstraints(minHeight: 82),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.lightGrey))),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style:
                            TextStyles.withColor(textcolor: AppColors.darkGrey)
                                .bodytext3),
                    const SizedBox(height: 8),
                    Text(value.isEmpty ? '–' : value,
                        style:
                            TextStyles.withColor(textcolor: AppColors.deepBlue)
                                .headline3),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const AppIcon('edit'),
            ],
          ),
        ),
      );
}
