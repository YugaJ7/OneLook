import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/data/repository/auth_repository.dart';

class ForgotController extends GetxController {
  final AuthRepository _authRepo = Get.find();

  var emailController = TextEditingController();
  var isLoading = false.obs;

  void confirmEmail() async {
    if (isLoading.value) return;

    final email = emailController.text.trim();
    if (email.isEmpty) {
      _showError('Please enter your email');
      return;
    }

    isLoading.value = true;
    try {
      await _authRepo.sendPasswordReset(email);
      // Closed means the user went back while the email was being sent.
      if (!isClosed) Get.offAllNamed('/confirm');
    } catch (e) {
      if (isClosed) return;
      _showError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      isLoading.value = false;
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: Duration(seconds: 2),
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}
