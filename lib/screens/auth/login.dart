import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/auth/auth_page.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/auth/login_controller.dart';

class LoginScreen extends StatelessWidget {
  final LoginController controller = Get.find();

  LoginScreen({super.key});

  @override
  Widget build(BuildContext context) => AuthPage(
        title: 'Welcome back',
        overlap: AuthSwitch.overlap,
        fields: [
          AppInput(
            label: 'E-mail',
            hint: 'Enter your e-mail here',
            icon: 'email',
            controller: controller.emailController,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
          ),
          const SizedBox(height: 20),
          AppInput(
            label: 'Password',
            hint: 'Place the password here',
            icon: 'locked',
            controller: controller.passwordController,
            isPassword: true,
            autofillHints: const [AutofillHints.password],
            onSubmitted: controller.login,
          ),
          const SizedBox(height: 5),
          Center(
            child: TextButton(
              onPressed: () => Get.toNamed('/forgotpassword'),
              child: Text(
                'Forgot your password?',
                style: TextStyles.withColor(textcolor: AppColors.purplePlum)
                    .bodytext3,
              ),
            ),
          ),
        ],
        actions: [
          Obx(() => AppButton(
                label: 'Log in',
                isLoading: controller.isLoading.value,
                onPressed: controller.login,
              )),
          const SizedBox(height: 20),
          const AuthSwitch(
            question: "Don't have an account yet?",
            label: 'Sign up',
            route: '/signup',
          ),
        ],
      );
}
