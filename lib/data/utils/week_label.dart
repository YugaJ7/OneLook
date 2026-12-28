const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String _two(int n) => n.toString().padLeft(2, '0');

DateTime _weekEnd(DateTime start) =>
    DateTime(start.year, start.month, start.day + 6);

/// Full title for the selected week, e.g. "25 – 31 July" or "28 June – 4 July".
String weekTitle(DateTime start) {
  final end = _weekEnd(start);
  if (start.month == end.month && start.year == end.year) {
    return '${start.day} \u2013 ${end.day} ${_months[end.month - 1]}';
  }
  return '${start.day} ${_months[start.month - 1]} \u2013 '
      '${end.day} ${_months[end.month - 1]}';
}

/// Compact title for unselected weeks in the carousel, e.g. "18 - 24".
String weekShortTitle(DateTime start) {
  final end = _weekEnd(start);
  return '${start.day} - ${end.day}';
}

/// Numeric date range, e.g. "07/25 - 07/31".
String weekRange(DateTime start) {
  final end = _weekEnd(start);
  return '${_two(start.month)}/${_two(start.day)} - '
      '${_two(end.month)}/${_two(end.day)}';
}
