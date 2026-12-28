import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';

class ChangesSavedScreen extends StatelessWidget {
  const ChangesSavedScreen({super.key});

  @override
  Widget build(BuildContext context) => ResultScreen(
        illustration: 'confirmation',
        title: 'Changes added\nsuccessfully',
        buttonLabel: 'Back to Home',
        onPressed: () => goToTab(NavbarController.homeTab),
        onClose: () => Get.back(closeOverlays: true),
      );
}

/// Closes everything above the tabs and opens tab [index].
void goToTab(int index) {
  Get.find<NavbarController>().changeIndex(index);
  Get.until((route) => route.settings.name == '/navbar' || route.isFirst);
}
