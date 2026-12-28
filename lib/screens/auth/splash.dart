import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/auth/splash_controller.dart';

class SplashScreen extends StatelessWidget {
  final SplashController controller = Get.find();

  SplashScreen({super.key});

  static final _headline =
      TextStyles.withColor(textcolor: AppColors.deepBlue).headline1;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.white,
        body: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SlideTransition(
                        position: controller.logoAnimation,
                        child: SvgPicture.asset('assets/logo.svg',
                            height: 104, width: 104),
                      ),
                      Obx(() => _reveal(
                          controller.showText.value, _buildText(context))),
                    ],
                  ),
                ),
              ),
            ),
            Obx(() => _reveal(
                  controller.showStartButton.value,
                  Padding(
                    padding:
                        EdgeInsets.fromLTRB(24, 0, 24, bottomSpace(context)),
                    child: AppButton(
                      label: "Let's start",
                      onPressed: () => Get.offNamed('/onboarding'),
                    ),
                  ),
                )),
          ],
        ),
      );

  /// Keeps the space of [child] free, so nothing jumps when it appears.
  Widget _reveal(bool isShown, Widget child) => Visibility(
        visible: isShown,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: FadeTransition(opacity: controller.textOpacity, child: child),
      );

  Widget _buildText(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        child: Column(
          children: [
            Text('Welcome to\nOneLook',
                textAlign: TextAlign.center,
                textScaler: titleScaler(context),
                style: _headline),
            const SizedBox(height: 26),
            Text('Just take a look and take action!',
                textAlign: TextAlign.center,
                style: TextStyles.withColor(textcolor: AppColors.coldGrey)
                    .bodytext1),
          ],
        ),
      );
}
