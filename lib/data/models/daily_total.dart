/// What Health Connect or Apple Health adds up per day.
enum HealthTotal {
  steps,

  /// In kilometres.
  distance,

  /// Active calories in kcal, without what the body burns at rest.
  calories,

  /// In minutes, on the day the user woke up.
  sleep,

  /// In millilitres.
  water,
}

class DailyTotal {
  final HealthTotal kind;

  /// Midnight at the start of the day.
  final DateTime day;
  final double value;

  const DailyTotal(this.kind, this.day, this.value);
}
