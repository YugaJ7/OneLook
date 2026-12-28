import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/auth/auth_page.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/auth/forgot_controller.dart';

class ForgotScreen extends StatelessWidget {
  final ForgotController controller = Get.find();

  ForgotScreen({super.key});

  @override
  Widget build(BuildContext context) => AuthPage(
        title: 'Enter your e-mail',
        fields: [
          Text(
            'You will receive a link to confirm the password change to the e-mail address provided',
            style:
                TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext2,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          AppInput(
            label: 'E-mail',
            hint: 'Enter your e-mail here',
            icon: 'email',
            controller: controller.emailController,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            onSubmitted: controller.confirmEmail,
          ),
        ],
        actions: [
          Obx(() => AppButton(
                label: 'Confirm e-mail',
                isLoading: controller.isLoading.value,
                onPressed: controller.confirmEmail,
              )),
        ],
      );
}

/// Shown whether or not the address has an account, so nobody can use the form
/// to find out.
class ConfirmScreen extends StatelessWidget {
  const ConfirmScreen({super.key});

  @override
  Widget build(BuildContext context) => ResultScreen(
        illustration: 'password',
        title:
            "If this e-mail has an account, we've sent it a link to change the password",
        buttonLabel: 'Log in',
        onPressed: () => Get.offAllNamed('/login'),
      );
}
