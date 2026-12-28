import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/auth/auth_form.dart';
import 'package:onelook/data/repository/auth_repository.dart';

class LoginController extends GetxController with AuthForm {
  final AuthRepository _authRepo = Get.find();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) {
      showError('Please fill all fields');
      return;
    }
    if (await run(() => _authRepo.login(email: email, password: password))) {
      Get.offAllNamed('/navbar');
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
