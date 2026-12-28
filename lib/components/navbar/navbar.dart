import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/navbar/navbar_data.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';

class Navbar extends StatelessWidget {
  Navbar({super.key});

  final NavbarController controller = Get.find();

  static const _itemHeight = 72.0;
  static const _bottomSpace = 32.0;

  @override
  Widget build(BuildContext context) => Obx(() {
        final selected = controller.selectedIndex.value;
        return PopScope(
          canPop: selected == NavbarController.homeTab,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) controller.changeIndex(NavbarController.homeTab);
          },
          child: Scaffold(
            // Shows in the rounded corners of the bar.
            backgroundColor: selected == NavbarController.homeTab
                ? AppColors.lilacPetals
                : AppColors.white,
            body: NavbarData.screens[selected],
            bottomNavigationBar: _buildBar(context, selected),
          ),
        );
      });

  Widget _buildBar(BuildContext context, int selected) => Container(
        height: _itemHeight +
            max(_bottomSpace, MediaQuery.paddingOf(context).bottom),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.topCenter,
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          boxShadow: [
            BoxShadow(
              color: AppColors.tileShadow,
              blurRadius: 40,
              offset: Offset(0, -5),
            ),
          ],
        ),
        child: SizedBox(
          height: _itemHeight,
          child: Stack(
            children: [
              AnimatedAlign(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                alignment: Alignment(
                    -1 + 2 * selected / (NavbarData.icons.length - 1), 1),
                child: FractionallySizedBox(
                  widthFactor: 1 / NavbarData.icons.length,
                  child: const CircleAvatar(
                      radius: 20, backgroundColor: AppColors.violetLight),
                ),
              ),
              Row(
                children: [
                  for (int i = 0; i < NavbarData.icons.length; i++)
                    Expanded(child: _buildItem(i, isSelected: i == selected)),
                ],
              ),
            ],
          ),
        ),
      );

  Widget _buildItem(int index, {required bool isSelected}) => Semantics(
        button: true,
        selected: isSelected,
        label: NavbarData.labels[index],
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => controller.changeIndex(index),
          child: Container(
            height: _itemHeight,
            alignment: Alignment.bottomCenter,
            padding: const EdgeInsets.only(bottom: 8),
            child: Image.asset(
              (isSelected ? NavbarData.filledIcons : NavbarData.icons)[index],
              width: 24,
              height: 24,
            ),
          ),
        ),
      );
}
