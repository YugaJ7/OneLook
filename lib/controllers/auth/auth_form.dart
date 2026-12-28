import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Runs one account action at a time and shows what went wrong.
mixin AuthForm on GetxController {
  final isLoading = false.obs;

  /// Returns true when [action] succeeded.
  Future<bool> run(Future<void> Function() action) async {
    if (isLoading.value) return false;
    isLoading.value = true;
    try {
      await action();
      return true;
    } catch (e) {
      // Closed means the user left while it was running.
      if (!isClosed) showError(e.toString().replaceFirst('Exception: ', ''));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  void showError(String message) => Get.snackbar(
        'Error',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
}
