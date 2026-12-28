import 'package:flutter/material.dart';
import 'package:onelook/constants/app_color.dart';

/// Type scale of the design system. The design gives letter spacing as a
/// percentage of the font size, which [_style] converts to logical pixels.
class TextStyles {
  final Color? textcolor;

  TextStyles.withColor({this.textcolor});

  late final TextStyle headline1 =
      _style(textcolor, 30, FontWeight.w700, spacing: .002, height: 1.3);
  late final TextStyle headline2 =
      _style(textcolor, 20, FontWeight.w700, height: 1.3);
  late final TextStyle headline3 =
      _style(textcolor, 16, FontWeight.w700, spacing: 0);
  late final TextStyle bodytext1 = _style(textcolor, 16, FontWeight.w400);
  late final TextStyle bodytext1Bold = _style(textcolor, 16, FontWeight.w700);
  late final TextStyle bodytext2 = _style(textcolor, 14, FontWeight.w400);
  late final TextStyle bodytext2Bold = _style(textcolor, 14, FontWeight.w700);
  late final TextStyle bodytext3 = _style(textcolor, 12, FontWeight.w500);
  late final TextStyle bodytext3Bold = _style(textcolor, 12, FontWeight.w700);
  late final TextStyle percentage =
      _style(textcolor, 10, FontWeight.w600, spacing: .002, height: 1);

  static final TextStyle buttontext1 =
      _style(AppColors.white, 16, FontWeight.w600);
  static final TextStyle buttontext2 =
      _style(AppColors.purplePlum, 12, FontWeight.w600, height: 4 / 3);

  static const fontFamily = 'NotoSans';

  static TextStyle _style(Color? color, double size, FontWeight weight,
          {double spacing = .012, double height = 1.5}) =>
      TextStyle(
        fontFamily: fontFamily,
        color: color,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: size * spacing,
        height: height,
      );
}
