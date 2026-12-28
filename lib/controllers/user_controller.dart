import 'dart:async';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:onelook/controllers/notifications/inbox_controller.dart';
import 'package:onelook/controllers/notifications/reminder_controller.dart';
import 'package:onelook/controllers/settings/notification_settings_controller.dart';
import 'package:onelook/controllers/tracker_controller.dart';

class UserController extends GetxController {
  final RxString _userName = ''.obs;
  String get userName => _userName.value;

  final RxString _userEmail = ''.obs;
  String get userEmail => _userEmail.value;

  final Rx<User?> _currentUser = Rx<User?>(null);
  User? get currentUser => _currentUser.value;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    _auth.authStateChanges().listen(setUserData);
  }

  //Set user data after login/signup
  void setUserData(User? user) {
    final isSameUser = user?.uid == _currentUser.value?.uid;
    _currentUser.value = user;
    if (!isSameUser) _followData(user);
    if (user != null) {
      _userName.value = user.displayName ?? '';
      _userEmail.value = user.email ?? '';
      _loadProfile(user);
    } else {
      _userName.value = '';
      _userEmail.value = '';
    }
  }

  void setName(String name) => _userName.value = name;

  void _followData(User? user) {
    final tracker = Get.find<TrackerController>();
    if (user != null) {
      Get.find<NotificationSettingsController>().follow();
      return tracker.start();
    }
    tracker.stop();
    _endSession();
  }

  /// Also runs when Firebase ends the session, e.g. after a password reset on
  /// another device. The next user must not see anything of this one.
  void _endSession() {
    unawaited(Get.find<ReminderController>().clear());
    unawaited(Get.find<InboxController>().clear());
    unawaited(Get.find<NotificationSettingsController>().reset());
    Get.offAllNamed('/login');
  }

  Future<void> _loadProfile(User user) async {
    try {
      final document = _firestore.collection('users').doc(user.uid);
      final profile = (await document.get()).data()?['profile'];
      // Someone else may have logged in meanwhile.
      if (_auth.currentUser?.uid != user.uid || profile is! Map) return;
      final name = profile['name'];
      if (name is String && name.isNotEmpty) _userName.value = name;
      // The address changes in Firebase Auth once the link is opened.
      if (user.email != null && profile['email'] != user.email) {
        await document.set({
          'profile': {'email': user.email}
        }, SetOptions(merge: true));
      }
    } catch (e) {
      log('Loading the profile failed: $e');
    }
  }
}
