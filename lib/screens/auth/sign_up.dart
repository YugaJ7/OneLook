import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:onelook/components/auth/auth_page.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/form/password_rules_list.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/constants/app_links.dart';
import 'package:onelook/controllers/auth/sign_up_controller.dart';
import 'package:url_launcher/url_launcher.dart';

class SignUpScreen extends StatelessWidget {
  final SignUpController controller = Get.find();

  SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) => AuthPage(
        title: 'Create an account',
        overlap: AuthSwitch.overlap,
        fields: [
          AppInput(
            label: 'Full Name',
            hint: 'Enter your name',
            icon: 'username',
            controller: controller.fullNameController,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.name],
          ),
          const SizedBox(height: 12),
          AppInput(
            label: 'E-mail',
            hint: 'Enter your e-mail here',
            icon: 'email',
            controller: controller.emailController,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
          ),
          const SizedBox(height: 12),
          AppInput(
            label: 'Password',
            hint: 'Place the password here',
            icon: 'locked',
            controller: controller.passwordController,
            isPassword: true,
            autofillHints: const [AutofillHints.newPassword],
            onSubmitted: controller.signUp,
          ),
          PasswordRulesList(controller: controller.passwordController),
          const SizedBox(height: 20),
          const Divider(color: AppColors.lightGrey, height: 1),
          const SizedBox(height: 12),
          _buildConsent(),
        ],
        actions: [
          Obx(() => AppButton(
                label: 'Sign Up',
                isLoading: controller.isLoading.value,
                onPressed: controller.signUp,
              )),
          const SizedBox(height: 20),
          const AuthSwitch(
            question: 'Already have an account?',
            label: 'Login',
            route: '/login',
          ),
        ],
      );

  Widget _buildConsent() {
    final grey = TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext3;
    return Row(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: controller.isChecked.toggle,
          child: SizedBox(
            width: 24,
            height: 48,
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox.square(
                dimension: 16,
                child: Obx(() => Checkbox(
                      semanticLabel: 'Accept the Privacy Policy',
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      activeColor: AppColors.purplePlum,
                      side: const BorderSide(color: AppColors.darkGrey),
                      value: controller.isChecked.value,
                      onChanged: (value) =>
                          controller.isChecked.value = value ?? false,
                    )),
              ),
            ),
          ),
        ),
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GestureDetector(
                onTap: controller.isChecked.toggle,
                child: Text('By continuing you accept our ', style: grey),
              ),
              InkWell(
                onTap: _openPolicy,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text('Privacy Policy',
                      style: grey.copyWith(color: AppColors.purplePlum)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _openPolicy() async {
    final isOpen = await launchUrl(Uri.parse(AppLinks.privacyPolicy),
        mode: LaunchMode.externalApplication);
    if (!isOpen) controller.showError("Couldn't open the Privacy Policy.");
  }
}
