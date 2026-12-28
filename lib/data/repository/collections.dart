import 'package:onelook/data/models/activity_model.dart';
import 'package:onelook/data/models/activity_session.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/data/models/health_reading.dart';
import 'package:onelook/data/models/hydration_plan.dart';
import 'package:onelook/data/models/notification_settings.dart';
import 'package:onelook/data/models/water_intake.dart';
import 'package:onelook/data/repository/user_collection.dart';

/// How far back sessions and readings are loaded, for the Progress tab.
const historyLength = Duration(days: 92);

/// Drinks are many small documents, and only the last weeks are shown.
const _waterHistoryLength = Duration(days: 31);

String _daysAgo(Duration time) =>
    DateTime.now().subtract(time).toIso8601String();

String get _historyStart => _daysAgo(historyLength);

UserCollection<ActivityModel> activityCollection() => FirestoreCollection(
      name: 'activities',
      fromMap: ActivityModel.fromMap,
      toMap: (activity) => activity.toMap(),
    );

UserCollection<Goal> goalCollection() => FirestoreCollection(
      name: 'goals',
      fromMap: Goal.fromMap,
      toMap: (goal) => goal.toMap(),
    );

UserCollection<ActivitySession> sessionCollection() => FirestoreCollection(
      name: 'sessions',
      fromMap: ActivitySession.fromMap,
      toMap: (session) => session.toMap(),
      query: (c) => c.where('startedAt', isGreaterThanOrEqualTo: _historyStart),
    );

UserCollection<HealthReading> readingCollection() => FirestoreCollection(
      name: 'readings',
      fromMap: HealthReading.fromMap,
      toMap: (reading) => reading.toMap(),
      query: (c) => c.where('takenAt', isGreaterThanOrEqualTo: _historyStart),
    );

/// Holds one document, [HydrationPlan.documentId].
UserCollection<HydrationPlan> hydrationCollection() => FirestoreCollection(
      name: 'hydration',
      fromMap: HydrationPlan.fromMap,
      toMap: (plan) => plan.toMap(),
    );

UserCollection<WaterIntake> waterCollection() => FirestoreCollection(
      name: 'water',
      fromMap: WaterIntake.fromMap,
      toMap: (intake) => intake.toMap(),
      query: (c) => c.where('takenAt',
          isGreaterThanOrEqualTo: _daysAgo(_waterHistoryLength)),
    );

/// Holds one document, [NotificationSettings.documentId].
UserCollection<NotificationSettings> settingsCollection() =>
    FirestoreCollection(
      name: 'settings',
      fromMap: (_, data) => NotificationSettings.fromMap(data),
      toMap: (settings) => settings.toMap(),
    );
