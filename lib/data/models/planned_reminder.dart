/// A notification that is due at a certain time.
class PlannedReminder {
  final DateTime at;
  final String title;
  final String body;

  const PlannedReminder(
      {required this.at, required this.title, required this.body});
}
