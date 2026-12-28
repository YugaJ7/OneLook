import 'package:get/get.dart';
import 'package:onelook/controllers/account/account_controller.dart';
import 'package:onelook/screens/account/account_forms.dart';
import 'package:onelook/screens/account/personal_data.dart';

BindingsBuilder _form() => BindingsBuilder(() {
      Get.put<AccountController>(AccountController());
    });

/// The user's name, e-mail address and password.
final List<GetPage> accountRoutes = [
  GetPage(name: '/personal_data', page: () => const PersonalDataScreen()),
  GetPage(name: '/edit_name', page: () => EditNameScreen(), binding: _form()),
  GetPage(name: '/edit_email', page: () => EditEmailScreen(), binding: _form()),
  GetPage(
      name: '/change_password',
      page: () => ChangePasswordScreen(),
      binding: _form()),
  GetPage(name: '/password_changed', page: () => const PasswordChangedScreen()),
];
