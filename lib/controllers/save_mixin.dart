import 'dart:developer';

import 'package:get/get.dart';
import 'package:onelook/data/utils/firestore_write.dart';

/// Saving for form controllers: one save at a time, with feedback.
mixin SaveMixin on GetxController {
  final isSaving = false.obs;

  /// Runs [write]. Returns true once the change is stored, on the server or,
  /// while offline, on this device.
  Future<bool> save(Future<void> Function() write) async {
    if (isSaving.value) return false;
    isSaving.value = true;
    try {
      await confirmWrite(write());
      return true;
    } catch (e) {
      log('Save failed: $e');
      Get.snackbar('Error', "Couldn't save your changes. Please try again.");
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  /// Leaves the form, unless the user already did.
  void closeForm(String message) {
    // closeOverlays: Get.back() would only dismiss an open snackbar.
    if (!isClosed) Get.back(closeOverlays: true);
    Get.snackbar('Success', message);
  }

  /// Replaces an edit form with the "Changes added" screen.
  void showChangesSaved() {
    if (!isClosed) Get.offNamed('/changes_saved');
  }
}
