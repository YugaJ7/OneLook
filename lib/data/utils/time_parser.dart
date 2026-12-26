final _amPmTime = RegExp(r'^(\d{1,2}):(\d{2}) (AM|PM)$');

/// Minutes since midnight for a time like "8:00 AM", or null if [timeString]
/// isn't one. Older supplements were saved with the literal text "Custom".
int? tryParseMinutesOfDay(String timeString) {
  final match = _amPmTime.firstMatch(timeString.trim());
  if (match == null) return null;

  final hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  if (hour < 1 || hour > 12 || minute > 59) return null;

  final hour24 = hour % 12 + (match.group(3) == 'PM' ? 12 : 0);
  return hour24 * 60 + minute;
}
