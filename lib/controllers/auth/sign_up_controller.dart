import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/auth/auth_form.dart';
import 'package:onelook/data/repository/auth_repository.dart';
import 'package:onelook/data/utils/password_rules.dart';

class SignUpController extends GetxController with AuthForm {
  final AuthRepository _authRepo = Get.find();

  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final isChecked = false.obs;

  String? _problem(String name, String email, String password) {
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      return 'Please fill all fields';
    }
    if (!PasswordRule.allMetBy(password)) {
      return "The password doesn't meet all the rules yet.";
    }
    return isChecked.value ? null : 'Please accept the Privacy Policy.';
  }

  Future<void> signUp() async {
    final name = fullNameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final problem = _problem(name, email, password);
    if (problem != null) {
      showError(problem);
      return;
    }
    if (await run(
        () => _authRepo.signUp(name: name, email: email, password: password))) {
      Get.offAllNamed('/navbar');
    }
  }

  @override
  void onClose() {
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
