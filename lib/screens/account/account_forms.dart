import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/auth/auth_page.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/form/password_rules_list.dart';
import 'package:onelook/controllers/account/account_controller.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';
import 'package:onelook/screens/manager/changes_saved.dart';

class EditNameScreen extends StatelessWidget {
  final AccountController controller = Get.find();

  EditNameScreen({super.key});

  @override
  Widget build(BuildContext context) => _AccountForm(
        title: 'Edit Your Full Name',
        controller: controller,
        onConfirm: controller.saveName,
        fields: [
          AppInput(
            label: 'Full Name',
            hint: 'Enter your name',
            icon: 'username',
            controller: controller.nameController,
            textCapitalization: TextCapitalization.words,
            onSubmitted: controller.saveName,
          ),
        ],
      );
}

class EditEmailScreen extends StatelessWidget {
  final AccountController controller = Get.find();

  EditEmailScreen({super.key});

  @override
  Widget build(BuildContext context) => _AccountForm(
        title: 'Edit Your E-mail Address',
        controller: controller,
        onConfirm: controller.saveEmail,
        fields: [
          AppInput(
            label: 'E-mail',
            hint: 'Enter your e-mail here',
            icon: 'email',
            controller: controller.emailController,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          _CurrentPassword(
              controller: controller, onSubmitted: controller.saveEmail),
        ],
      );
}

class ChangePasswordScreen extends StatelessWidget {
  final AccountController controller = Get.find();

  ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) => _AccountForm(
        title: 'Enter a new password',
        confirmLabel: 'Confirm password',
        controller: controller,
        onConfirm: controller.savePassword,
        fields: [
          _CurrentPassword(controller: controller),
          const SizedBox(height: 12),
          AppInput(
            label: 'New password',
            hint: 'Place new password here',
            icon: 'locked',
            controller: controller.newPasswordController,
            isPassword: true,
            autofillHints: const [AutofillHints.newPassword],
            onSubmitted: controller.savePassword,
          ),
          PasswordRulesList(controller: controller.newPasswordController),
        ],
      );
}

class PasswordChangedScreen extends StatelessWidget {
  const PasswordChangedScreen({super.key});

  @override
  Widget build(BuildContext context) => ResultScreen(
        illustration: 'password',
        title: 'Your password has\nbeen changed',
        buttonLabel: 'Back to Home',
        onPressed: () => goToTab(NavbarController.homeTab),
      );
}

class _CurrentPassword extends StatelessWidget {
  final AccountController controller;
  final VoidCallback? onSubmitted;

  const _CurrentPassword({required this.controller, this.onSubmitted});

  @override
  Widget build(BuildContext context) => AppInput(
        label: 'Current password',
        hint: 'Place the password here',
        icon: 'locked',
        controller: controller.passwordController,
        isPassword: true,
        autofillHints: const [AutofillHints.password],
        onSubmitted: onSubmitted,
      );
}

class _AccountForm extends StatelessWidget {
  final String title;
  final String confirmLabel;
  final AccountController controller;
  final VoidCallback onConfirm;
  final List<Widget> fields;

  const _AccountForm({
    required this.title,
    this.confirmLabel = 'Confirm changes',
    required this.controller,
    required this.onConfirm,
    required this.fields,
  });

  @override
  Widget build(BuildContext context) => AuthPage(
        title: title,
        fields: fields,
        actions: [
          Obx(() => AppButton(
                label: confirmLabel,
                isLoading: controller.isLoading.value,
                onPressed: onConfirm,
              )),
          const SizedBox(height: 20),
          AppButton(
            label: 'Cancel',
            variant: AppButtonVariant.secondary,
            icon: AppButtonIcon.cancel,
            onPressed: () => Navigator.maybePop(context),
          ),
        ],
      );
}
