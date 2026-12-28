/// Days of the week as in [DateTime.weekday]: 1 is Monday, 7 is Sunday.
const allWeekdays = [1, 2, 3, 4, 5, 6, 7];

const _names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// The days in [value], or every day when there are none: items saved before
/// days could be chosen have no list.
List<int> readWeekdays(Object? value) {
  if (value is! List) return allWeekdays;
  final days = allWeekdays.where(value.contains).toList();
  return days.isEmpty ? allWeekdays : days;
}

/// "Every day", "Weekdays", "Weekends" or "Mon, Wed, Fri".
String weekdaysLabel(List<int> days) {
  final sorted = allWeekdays.where(days.contains).toList();
  return switch (sorted.join()) {
    '1234567' => 'Every day',
    '12345' => 'Weekdays',
    '67' => 'Weekends',
    _ => sorted.map((day) => _names[day - 1]).join(', '),
  };
}
