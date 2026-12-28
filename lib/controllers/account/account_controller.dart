import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/auth/auth_form.dart';
import 'package:onelook/controllers/user_controller.dart';
import 'package:onelook/data/repository/auth_repository.dart';
import 'package:onelook/data/utils/password_rules.dart';

/// Backs the forms that change the name, e-mail address and password.
class AccountController extends GetxController with AuthForm {
  final AuthRepository _authRepo = Get.find();
  final UserController _user = Get.find();

  late final nameController = TextEditingController(text: _user.userName);
  late final emailController = TextEditingController(text: _user.userEmail);
  final passwordController = TextEditingController();
  final newPasswordController = TextEditingController();

  Future<void> saveName() async {
    final name = nameController.text.trim();
    if (name.isEmpty) return showError('Please enter your name');
    if (await run(() => _authRepo.updateName(name)) && !isClosed) {
      Get.offNamed('/changes_saved');
    }
  }

  Future<void> saveEmail() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) {
      return showError('Please fill all fields');
    }
    if (email == _user.userEmail) {
      return showError('This is already your e-mail address.');
    }
    final isSent = await run(
        () => _authRepo.changeEmail(email: email, password: password));
    if (!isSent || isClosed) return;
    Get.back(closeOverlays: true);
    Get.snackbar(
      'Check your inbox',
      'Open the link we sent to $email to confirm the change. '
          'After that, log in with the new address.',
      duration: const Duration(seconds: 6),
    );
  }

  Future<void> savePassword() async {
    final current = passwordController.text.trim();
    final next = newPasswordController.text.trim();
    if (current.isEmpty) return showError('Please enter your current password');
    if (!PasswordRule.allMetBy(next)) {
      return showError("The new password doesn't meet all the rules yet.");
    }
    final isChanged =
        await run(() => _authRepo.changePassword(current: current, next: next));
    if (isChanged && !isClosed) Get.offNamed('/password_changed');
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    newPasswordController.dispose();
    super.onClose();
  }
}
