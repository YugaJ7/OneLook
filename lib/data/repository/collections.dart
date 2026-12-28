import 'package:onelook/data/models/activity_model.dart';
import 'package:onelook/data/models/activity_session.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/data/models/health_reading.dart';
import 'package:onelook/data/repository/user_collection.dart';

/// How far back sessions and readings are loaded, for the Progress tab.
const historyLength = Duration(days: 92);

String get _historyStart =>
    DateTime.now().subtract(historyLength).toIso8601String();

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
