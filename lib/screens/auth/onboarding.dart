import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/controllers/auth/onboarding_controller.dart';
import 'package:onelook/components/style/text.dart';

class OnboardingScreen extends StatelessWidget {
  final OnboardingController controller = Get.find();

  OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.violetLight,
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: controller.pageController,
                  onPageChanged: controller.setCurrentPage,
                  itemCount: controller.pages.length,
                  itemBuilder: (_, index) => OnboardingPage(
                    image: controller.pages[index]['image'] ?? '',
                    title: controller.pages[index]['title'] ?? '',
                    description: controller.pages[index]['description'] ?? '',
                  ),
                ),
              ),
              _buildNextButton(),
              const SizedBox(height: 40),
              Padding(
                padding: EdgeInsets.only(
                    bottom: max(20, MediaQuery.paddingOf(context).bottom + 8)),
                child: Obx(() => Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        controller.pages.length,
                        (index) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          width: 58,
                          height: 4.0,
                          decoration: BoxDecoration(
                            color: index <= controller.currentPage.value
                                ? AppColors.purplePlum
                                : AppColors.lilacPetalsDark,
                            borderRadius: BorderRadius.circular(2.0),
                          ),
                        ),
                      ),
                    )),
              ),
            ],
          ),
          Positioned(
            // The touch area starts 8 px above the button.
            top: topInset(context) - 12,
            right: 24,
            child: AppSmallButton(
              label: 'Skip intro',
              onPressed: () => Get.offNamed('/login'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextButton() => DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppColors.purplePlum.withAlpha(128),
              blurRadius: 24,
              spreadRadius: -12,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: SizedBox.square(
          dimension: 88,
          child: IconButton(
            tooltip: 'Next',
            onPressed: controller.nextPage,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.purplePlum,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
            ),
            icon: Image.asset('assets/arrowright.png', width: 40, height: 40),
          ),
        ),
      );
}

class OnboardingPage extends StatelessWidget {
  final String image;
  final String title;
  final String description;

  const OnboardingPage({
    super.key,
    required this.image,
    required this.title,
    required this.description,
  });

  static const _illustrationSize = 300.0;
  static const _minIllustrationSize = 100.0;

  /// The title, the description and the gaps, at the normal text size.
  static const _textHeight = 186.0;

  @override
  Widget build(BuildContext context) => Padding(
        // Stays below the skip button.
        padding: EdgeInsets.fromLTRB(24, topInset(context) + 36, 24, 0),
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: _bottomSpace),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  minHeight: max(0, constraints.maxHeight - _bottomSpace)),
              child: _buildContent(context, constraints.maxHeight),
            ),
          ),
        ),
      );

  static const _bottomSpace = 42.0;

  Widget _buildContent(BuildContext context, double height) {
    final textHeight = titleScaler(context).scale(_textHeight);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ExcludeSemantics(
          child: SvgPicture.asset(
            image,
            height: (height - _bottomSpace - textHeight)
                .clamp(_minIllustrationSize, _illustrationSize),
          ),
        ),
        const SizedBox(height: 40),
        Text(
          title,
          textScaler: titleScaler(context),
          style: TextStyles.withColor(textcolor: AppColors.deepBlue).headline1,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        Text(
          description,
          style: TextStyles.withColor(textcolor: AppColors.coldGrey).bodytext1,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
