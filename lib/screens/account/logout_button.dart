import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/data/repository/auth_repository.dart';

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  // UserController opens the login screen when the session ends.
  Future<void> _logout() async {
    try {
      await Get.find<AuthRepository>().logout();
    } catch (_) {
      Get.snackbar('Error', "Couldn't log out. Please try again.");
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: AppButton(
          label: 'Log out',
          variant: AppButtonVariant.secondary,
          icon: AppButtonIcon.none,
          onPressed: _logout,
        ),
      );
}
