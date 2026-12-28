import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/auth/auth_form.dart';
import 'package:onelook/data/repository/auth_repository.dart';

class ForgotController extends GetxController with AuthForm {
  final AuthRepository _authRepo = Get.find();

  final emailController = TextEditingController();

  Future<void> confirmEmail() async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      showError('Please enter your email');
      return;
    }
    final isSent = await run(() => _authRepo.sendPasswordReset(email));
    // Closed means the user went back while the email was being sent.
    if (isSent && !isClosed) Get.offAllNamed('/confirm');
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}
