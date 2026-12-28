import 'package:onelook/data/models/activity_kind.dart';
import 'package:onelook/data/utils/parse.dart';

/// Time the user actually spent on an activity.
class ActivitySession {
  final String id;
  final String form;
  final DateTime startedAt;
  final Duration elapsed;

  /// Measured by the phone or watch; null when nothing measured them.
  final int? steps;
  final int calories;
  final double? breathRateBefore;
  final double? breathRateAfter;

  const ActivitySession({
    this.id = '',
    required this.form,
    required this.startedAt,
    required this.elapsed,
    this.steps,
    required this.calories,
    this.breathRateBefore,
    this.breathRateAfter,
  });

  factory ActivitySession.fromMap(String id, Map<String, dynamic> data) =>
      ActivitySession(
        id: id,
        form: readString(data['form'], 'Exercise'),
        startedAt: readDate(data['startedAt']) ?? DateTime(2025),
        elapsed: Duration(seconds: readInt(data['seconds'])),
        steps: data['steps'] == null ? null : readInt(data['steps']),
        calories: readInt(data['calories']),
        breathRateBefore: readDouble(data['breathRateBefore']),
        breathRateAfter: readDouble(data['breathRateAfter']),
      );

  ActivityKind get kind => ActivityKind.of(form);

  Map<String, dynamic> toMap() => {
        'form': form,
        'startedAt': startedAt.toIso8601String(),
        'seconds': elapsed.inSeconds,
        'steps': steps,
        'calories': calories,
        'breathRateBefore': breathRateBefore,
        'breathRateAfter': breathRateAfter,
      };
}
