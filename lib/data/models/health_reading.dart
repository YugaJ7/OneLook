import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/utils/parse.dart';

/// One measurement, typed in by the user or read from Health Connect.
class HealthReading {
  static const ecgNormal = 0.0;
  static const ecgIrregular = 1.0;

  final String id;
  final HealthMetric metric;

  /// Systolic for blood pressure; [ecgNormal] or [ecgIrregular] for an ECG.
  final double value;

  /// Diastolic; only for blood pressure.
  final double? secondValue;
  final DateTime takenAt;

  const HealthReading({
    this.id = '',
    required this.metric,
    required this.value,
    this.secondValue,
    required this.takenAt,
  });

  /// Throws a [FormatException] when the document has no usable value.
  factory HealthReading.fromMap(String id, Map<String, dynamic> data) {
    final metric = HealthMetric.values.asNameMap()[data['metric']];
    final value = readDouble(data['value']);
    final takenAt = readDate(data['takenAt']);
    if (metric == null || value == null || takenAt == null) {
      throw FormatException('Unreadable health reading', data);
    }
    return HealthReading(
      id: id,
      metric: metric,
      value: value,
      secondValue: readDouble(data['secondValue']),
      takenAt: takenAt,
    );
  }

  static String _number(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);

  String get label => switch (metric) {
        HealthMetric.ecg => value == ecgNormal ? 'Normal' : 'Irregular',
        HealthMetric.bloodPressure =>
          '${_number(value)} / ${secondValue == null ? '–' : _number(secondValue!)}',
        _ => '${_number(value)} ${metric.unit}',
      };

  Map<String, dynamic> toMap() => {
        'metric': metric.name,
        'value': value,
        'secondValue': secondValue,
        'takenAt': takenAt.toIso8601String(),
      };
}
