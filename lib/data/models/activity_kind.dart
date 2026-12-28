/// A kind of exercise the app knows: its icon and how much energy it takes.
class ActivityKind {
  final String label;
  final String icon;

  /// Metabolic equivalent: energy used compared with sitting still.
  final double met;

  const ActivityKind(this.label, this.icon, this.met);

  static const breathing = ActivityKind('Breathing', 'breath', 1.3);

  static const all = [
    ActivityKind('Running', 'running', 9.8),
    ActivityKind('Walking', 'walking', 3.5),
    ActivityKind('Cycling', 'biking', 7.5),
    ActivityKind('Fitness', 'fitness', 5),
    ActivityKind('Yoga', 'yoga', 2.5),
    ActivityKind('Exercise', 'exercise', 5),
    ActivityKind('Rollers', 'rollers', 7),
    breathing,
  ];

  /// Activities saved with a label that is no longer offered still show up.
  static ActivityKind of(String label) => all.firstWhere(
        (kind) => kind.label == label,
        orElse: () => ActivityKind(label, 'exercise', 3),
      );

  bool get isBreathing => label == breathing.label;

  static const _averageWeightKg = 70;

  /// Rough estimate; the app doesn't know the user's weight.
  int estimateCalories(Duration time) =>
      (met * _averageWeightKg * time.inSeconds / 3600).round();
}
