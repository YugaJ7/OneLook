/// How a reading compares with the usual range of a healthy adult at rest.
enum ReadingLevel { normal, borderline, outOfRange }

/// A vital sign the app tracks.
enum HealthMetric {
  breathRate(
      title: 'Breath Rate',
      unitName: 'Breaths Per Minute',
      unit: 'BrPM',
      icon: 'stats_breath',
      min: 4,
      max: 60,
      normal: (12, 20),
      borderline: (12, 25)),
  heartRate(
      title: 'Heart Rate',
      unitName: 'Beats Per Minute',
      unit: 'BPM',
      icon: 'stats_heart',
      min: 25,
      max: 250,
      normal: (60, 100),
      borderline: (50, 120)),
  bloodPressure(
      title: 'Blood Pressure',
      unitName: 'Systolic / Diastolic, mmHg',
      unit: 'mmHg',
      icon: 'stats_blood',
      min: 60,
      max: 260,
      normal: (90, 120),
      borderline: (85, 140)),
  ecg(
      title: 'Electrocardiogram (ECG)',
      unitName: 'Result of each day',
      unit: '',
      icon: 'stats_ecg',
      min: 0,
      max: 1,
      normal: (0, 0),
      borderline: (0, 0)),
  temperature(
      title: 'Body Temperature',
      unitName: 'In °C',
      unit: '°C',
      icon: 'stats_temp',
      min: 30,
      max: 45,
      normal: (36.1, 37.2),
      borderline: (35.5, 38));

  final String title;
  final String unitName;
  final String unit;
  final String icon;

  /// Values outside [min]..[max] are typing mistakes, not readings.
  final double min;
  final double max;
  final (double, double) normal;
  final (double, double) borderline;

  const HealthMetric({
    required this.title,
    required this.unitName,
    required this.unit,
    required this.icon,
    required this.min,
    required this.max,
    required this.normal,
    required this.borderline,
  });

  ReadingLevel levelOf(double value) {
    if (value >= normal.$1 && value <= normal.$2) return ReadingLevel.normal;
    if (value >= borderline.$1 && value <= borderline.$2) {
      return ReadingLevel.borderline;
    }
    return ReadingLevel.outOfRange;
  }

  bool accepts(double value) => value >= min && value <= max;
}
