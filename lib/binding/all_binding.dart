import 'package:get/get.dart';
import 'package:onelook/controllers/auth/forgot_controller.dart';
import 'package:onelook/controllers/auth/login_controller.dart';
import 'package:onelook/controllers/auth/onboarding_controller.dart';
import 'package:onelook/controllers/auth/sign_up_controller.dart';
import 'package:onelook/controllers/auth/splash_controller.dart';
import 'package:onelook/controllers/home/home.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';
import 'package:onelook/controllers/notifications/inbox_controller.dart';
import 'package:onelook/controllers/notifications/reminder_controller.dart';
import 'package:onelook/controllers/settings/notification_settings_controller.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/controllers/user_controller.dart';
import 'package:onelook/data/repository/auth_repository.dart';
import 'package:onelook/data/repository/collections.dart';
import 'package:onelook/data/services/notification_service.dart';

class InitialBinding implements Bindings {
  @override
  void dependencies() {
    // UserController starts the tracker, which needs the repository.
    Get.put<AuthRepository>(AuthRepository(), permanent: true);
    Get.put<TrackerController>(TrackerController(), permanent: true);
    Get.put<NotificationSettingsController>(
        NotificationSettingsController(cloud: settingsCollection()),
        permanent: true);
    Get.put<InboxController>(InboxController(), permanent: true);
    Get.put<ReminderController>(
        ReminderController(DeviceNotificationService(onTap: _openInbox)),
        permanent: true);
    Get.put<UserController>(UserController(), permanent: true);
  }
}

void _openInbox() {
  // Leaving a running activity would lose its time.
  if (Get.currentRoute == '/timer') return;
  if (Get.find<TrackerController>().isActive.value) {
    Get.toNamed('/notifications');
  }
}

// splash_binding.dart
class SplashBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SplashController());
  }
}

// onboarding_binding.dart
class OnboardingBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => OnboardingController());
  }
}

// login_binding.dart
class LoginBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => LoginController());
  }
}

// signup_binding.dart
class SignUpBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SignUpController());
  }
}

// forgot_binding.dart
class ForgotBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ForgotController());
  }
}

class NavbarBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => NavbarController());
    Get.lazyPut(() => HomeScreenController());
  }
}
