import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// An icon from `assets/ui`. Keeps its own colours unless [color] is given.
class AppIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color? color;

  const AppIcon(this.name, {super.key, this.size = 24, this.color});

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        'assets/ui/$name.svg',
        width: size,
        height: size,
        colorFilter:
            color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn),
      );
}
