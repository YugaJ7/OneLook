import 'package:flutter/material.dart';

/// A row of choices that scrolls sideways when it doesn't fit. It shows up to
/// the edge of the screen, past the padding of the form.
class HorizontalOptions extends StatelessWidget {
  final List<Widget> children;

  const HorizontalOptions({super.key, required this.children});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(spacing: 12, children: children),
      );
}
