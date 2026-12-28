/// "72" for whole numbers, "36.8" otherwise.
String formatNumber(double value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value.toStringAsFixed(1);

/// 10000 as "10 000", like in the design.
String formatThousands(int value) => value
    .toString()
    .replaceAllMapped(RegExp(r'(?<=\d)(?=(\d{3})+$)'), (_) => ' ');
