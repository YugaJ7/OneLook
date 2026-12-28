import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/constants/app_color.dart';

class ActivityManagerScreen extends StatelessWidget {
  const ActivityManagerScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Column(
            children: [
              const TopNav(title: 'Activity Manager'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      MenuRow(
                        title: 'Activities',
                        leading: Image.asset(
                          'assets/navbar/activity.png',
                          width: 24,
                          height: 24,
                        ),
                        onTap: () => Get.toNamed('/activities'),
                      ),
                      MenuRow(
                        title: 'Supplements',
                        leading: Image.asset(
                          'assets/settings/pills.png',
                          width: 24,
                          height: 24,
                        ),
                        onTap: () => Get.toNamed('/supplements'),
                      ),
                      MenuRow(
                        title: 'Hydration',
                        leading: Image.asset(
                          'assets/icons/drops.png',
                          width: 24,
                          height: 24,
                          color: AppColors.violet,
                        ),
                        onTap: () => Get.toNamed('/hydration'),
                      ),
                      MenuRow(
                        title: 'Goals',
                        leading: Image.asset(
                          'assets/settings/goals.png',
                          width: 24,
                          height: 24,
                        ),
                        onTap: () => Get.toNamed('/goals'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
