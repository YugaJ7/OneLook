import 'package:onelook/data/utils/parse.dart';

/// One drink.
class WaterIntake {
  final String id;
  final int amountMl;
  final DateTime takenAt;

  const WaterIntake({
    this.id = '',
    required this.amountMl,
    required this.takenAt,
  });

  factory WaterIntake.fromMap(String id, Map<String, dynamic> data) {
    final amount = readInt(data['amountMl']);
    return WaterIntake(
      id: id,
      amountMl: amount < 0 ? 0 : amount,
      takenAt: readDate(data['takenAt']) ?? DateTime(2025),
    );
  }

  Map<String, dynamic> toMap() => {
        'amountMl': amountMl,
        'takenAt': takenAt.toIso8601String(),
      };
}
