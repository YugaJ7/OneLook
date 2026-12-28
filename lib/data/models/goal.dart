import 'package:onelook/data/utils/number_label.dart';
import 'package:onelook/data/utils/parse.dart';

enum GoalKind {
  walking('Walking', 'Step', 'steps', 'walking', 1000, 100, 10000),
  calories('Calories', 'Calorie', 'kcal', 'kcal', 50, 100, 500),
  exercise('Exercise', 'Exercise', 'min', 'exercise', 5, 100, 30);

  final String label;

  /// As in "Daily Step Goal".
  final String title;
  final String unit;
  final String icon;

  /// Targets are multiples of [step], up to [maxSteps] of them.
  final int step;
  final int maxSteps;
  final int defaultTarget;

  const GoalKind(this.label, this.title, this.unit, this.icon, this.step,
      this.maxSteps, this.defaultTarget);
}

enum GoalRange {
  daily('Daily', 1),
  weekly('Weekly', 7),
  monthly('Monthly', 30);

  final String label;
  final int days;

  const GoalRange(this.label, this.days);

  /// The first moment of the period that contains [day]. Weeks start on Sunday.
  DateTime startOf(DateTime day) => switch (this) {
        GoalRange.daily => DateTime(day.year, day.month, day.day),
        GoalRange.weekly =>
          DateTime(day.year, day.month, day.day - day.weekday % 7),
        GoalRange.monthly => DateTime(day.year, day.month),
      };
}

class Goal {
  final String id;
  final GoalKind kind;
  final GoalRange range;
  final int target;
  final bool reminderBefore;
  final bool reminderAfter;
  final DateTime createdAt;

  const Goal({
    this.id = '',
    required this.kind,
    required this.range,
    required this.target,
    required this.reminderBefore,
    required this.reminderAfter,
    required this.createdAt,
  });

  factory Goal.fromMap(String id, Map<String, dynamic> data) {
    final kind = readEnum(GoalKind.values, data['kind'], GoalKind.walking);
    final target = readInt(data['target'], kind.defaultTarget);
    return Goal(
      id: id,
      kind: kind,
      range: readEnum(GoalRange.values, data['range'], GoalRange.daily),
      target: target > 0 ? target : kind.defaultTarget,
      reminderBefore: readBool(data['reminderBefore']),
      reminderAfter: readBool(data['reminderAfter']),
      createdAt: readDate(data['createdAt']) ?? DateTime(2025),
    );
  }

  String get title => '${range.label} ${kind.title} Goal';

  /// "10 000" for steps, "500 kcal" otherwise.
  String get targetLabel => kind == GoalKind.walking
      ? formatThousands(target)
      : '${formatThousands(target)} ${kind.unit}';

  Goal copyWith({int? target}) => Goal(
        id: id,
        kind: kind,
        range: range,
        target: target ?? this.target,
        reminderBefore: reminderBefore,
        reminderAfter: reminderAfter,
        createdAt: createdAt,
      );

  Map<String, dynamic> toMap() => {
        'kind': kind.name,
        'range': range.name,
        'target': target,
        'reminderBefore': reminderBefore,
        'reminderAfter': reminderAfter,
        'createdAt': createdAt.toIso8601String(),
      };
}
