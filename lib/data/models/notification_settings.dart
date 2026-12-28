import 'package:flutter/foundation.dart';

/// User preferences for local push notifications.
@immutable
class NotificationSettings {
  /// The ID that a user's settings are saved under.
  static const documentId = 'notifications';

  final bool isEnabled;
  final bool generalProgress;
  final bool unfinishedActivity;
  final bool dailyGoalProgress;
  final bool goalCompletion;
  final bool dailyReports;
  final bool monthlyReports;

  const NotificationSettings({
    this.isEnabled = true,
    this.generalProgress = true,
    this.unfinishedActivity = true,
    this.dailyGoalProgress = true,
    this.goalCompletion = true,
    this.dailyReports = true,
    this.monthlyReports = true,
  });

  factory NotificationSettings.fromMap(Map<String, dynamic> map) {
    bool readBool(String key) {
      final value = map[key];
      return value is bool ? value : true;
    }

    return NotificationSettings(
      isEnabled: readBool('isEnabled'),
      generalProgress: readBool('generalProgress'),
      unfinishedActivity: readBool('unfinishedActivity'),
      dailyGoalProgress: readBool('dailyGoalProgress'),
      goalCompletion: readBool('goalCompletion'),
      dailyReports: readBool('dailyReports'),
      monthlyReports: readBool('monthlyReports'),
    );
  }

  Map<String, dynamic> toMap() => {
        'isEnabled': isEnabled,
        'generalProgress': generalProgress,
        'unfinishedActivity': unfinishedActivity,
        'dailyGoalProgress': dailyGoalProgress,
        'goalCompletion': goalCompletion,
        'dailyReports': dailyReports,
        'monthlyReports': monthlyReports,
      };

  NotificationSettings copyWith({
    bool? isEnabled,
    bool? generalProgress,
    bool? unfinishedActivity,
    bool? dailyGoalProgress,
    bool? goalCompletion,
    bool? dailyReports,
    bool? monthlyReports,
  }) =>
      NotificationSettings(
        isEnabled: isEnabled ?? this.isEnabled,
        generalProgress: generalProgress ?? this.generalProgress,
        unfinishedActivity: unfinishedActivity ?? this.unfinishedActivity,
        dailyGoalProgress: dailyGoalProgress ?? this.dailyGoalProgress,
        goalCompletion: goalCompletion ?? this.goalCompletion,
        dailyReports: dailyReports ?? this.dailyReports,
        monthlyReports: monthlyReports ?? this.monthlyReports,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationSettings &&
          runtimeType == other.runtimeType &&
          isEnabled == other.isEnabled &&
          generalProgress == other.generalProgress &&
          unfinishedActivity == other.unfinishedActivity &&
          dailyGoalProgress == other.dailyGoalProgress &&
          goalCompletion == other.goalCompletion &&
          dailyReports == other.dailyReports &&
          monthlyReports == other.monthlyReports;

  @override
  int get hashCode => Object.hash(
        isEnabled,
        generalProgress,
        unfinishedActivity,
        dailyGoalProgress,
        goalCompletion,
        dailyReports,
        monthlyReports,
      );
}
