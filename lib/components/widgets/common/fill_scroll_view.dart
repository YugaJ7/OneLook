import 'package:flutter/material.dart';

/// Puts [top] at the top and [bottom] at the bottom of the screen, and scrolls
/// when they don't both fit, e.g. on small screens or above the keyboard.
class FillScrollView extends StatelessWidget {
  final List<Widget> top;
  final List<Widget> bottom;

  const FillScrollView({super.key, required this.top, this.bottom = const []});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: top,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: bottom,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
