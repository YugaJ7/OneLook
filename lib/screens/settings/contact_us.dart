import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/constants/app_links.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final coldGreyBold =
        TextStyles.withColor(textcolor: AppColors.coldGrey).headline3;
    final darkGreyBody =
        TextStyles.withColor(textcolor: AppColors.darkGrey).bodytext1;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            const TopNav(title: 'Contact Us'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        SvgPicture.asset(
                          'assets/logosmall.svg',
                          width: 40,
                          height: 40,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'One Look',
                            style: TextStyles.withColor(
                                    textcolor: AppColors.deepBlue)
                                .headline2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _ContactRow(
                      icon: const AppIcon('phone', size: 18),
                      child: Text(AppLinks.contactPhone, style: coldGreyBold),
                    ),
                    _ContactRow(
                      icon: const AppIcon('email', size: 18),
                      child: Text(AppLinks.contactEmail, style: coldGreyBold),
                    ),
                    _ContactRow(
                      icon: const AppIcon('pin', size: 18),
                      alignTop: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppLinks.companyName, style: coldGreyBold),
                          Text(AppLinks.companyAddress, style: darkGreyBody),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final Widget icon;
  final Widget child;
  final bool alignTop;

  const _ContactRow({
    required this.icon,
    required this.child,
    this.alignTop = false,
  });

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.lightGrey)),
        ),
        child: Row(
          crossAxisAlignment:
              alignTop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.only(top: alignTop ? 3 : 0),
              child: icon,
            ),
            const SizedBox(width: 20),
            Expanded(child: child),
          ],
        ),
      );
}
