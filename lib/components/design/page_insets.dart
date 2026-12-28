import 'dart:math';

import 'package:flutter/widgets.dart';

/// The design has 40 px below the last button. Phones with a tall system bar
/// need more.
double bottomSpace(BuildContext context) =>
    max(40, MediaQuery.paddingOf(context).bottom + 16);

/// Height of the status bar, or 24 px as in the design when there is none.
double topInset(BuildContext context) =>
    max(24, MediaQuery.paddingOf(context).top);

/// Space above a scroll view that starts with a CloseHeader, whose button
/// reaches 8 px above the header.
double closeHeaderInset(BuildContext context) => topInset(context) - 8;

/// Page titles are large already. Growing them further would break their words
/// in two on a narrow phone.
TextScaler titleScaler(BuildContext context) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4);

/// For short labels in a fixed space, such as below an icon in a grid.
TextScaler labelScaler(BuildContext context) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2);
