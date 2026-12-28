import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/controllers/user_controller.dart';
import 'package:onelook/data/models/activity_model.dart';
import 'package:onelook/data/models/activity_session.dart';
import 'package:onelook/data/models/daily_total.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/data/models/health_reading.dart';
import 'package:onelook/data/models/hydration_plan.dart';
import 'package:onelook/data/models/supplement_model.dart';
import 'package:onelook/data/models/water_intake.dart';
import 'package:onelook/data/repository/auth_repository.dart';
import 'package:onelook/data/repository/supplement_repository.dart';
import 'package:onelook/data/repository/user_collection.dart';
import 'package:onelook/data/services/health_source.dart';
import 'package:onelook/data/utils/weekdays.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAuthRepository extends Fake implements AuthRepository {
  final List<String> resetEmails = [];
  Duration delay = Duration.zero;
  Object? error;

  @override
  String? get currentUserId => 'user-1';

  @override
  Future<void> sendPasswordReset(String email) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (error != null) throw error!;
    resetEmails.add(email);
  }

  /// The account changes that were asked for, in order.
  final List<String> changes = [];

  Future<void> _change(String change) async {
    if (error != null) throw error!;
    changes.add(change);
  }

  @override
  Future<void> updateName(String name) => _change('name $name');

  @override
  Future<void> changeEmail({required String email, required String password}) =>
      _change('email $email $password');

  @override
  Future<void> changePassword(
          {required String current, required String next}) =>
      _change('password $current $next');

  @override
  Future<void> logout() => _change('logout');
}

class FakeUserController extends GetxController implements UserController {
  final name = ''.obs;

  @override
  String get userEmail => 'me@example.com';

  @override
  String get userName => name.value;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Keeps documents in memory. Each one goes through its map, as in Firestore.
class MemoryCollection<T> implements UserCollection<T> {
  MemoryCollection(this.fromMap, this.toMap);

  final T Function(String id, Map<String, dynamic> data) fromMap;
  final Map<String, dynamic> Function(T item) toMap;
  final Map<String, Map<String, dynamic>> docs = {};
  final _changes = StreamController<void>.broadcast();
  Duration delay = Duration.zero;
  Object? error;
  Object? loadError;

  List<T> get items =>
      [for (final MapEntry(:key, :value) in docs.entries) fromMap(key, value)];

  void put(String id, T item) {
    docs[id] = toMap(item);
    _changes.add(null);
  }

  @override
  Stream<List<T>> watch() async* {
    if (loadError != null) throw loadError!;
    yield items;
    yield* _changes.stream.map((_) => items);
  }

  @override
  Future<void> save(String id, T item) async {
    if (error != null) throw error!;
    put(id.isEmpty ? 'doc-${docs.length}' : id, item);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  @override
  Future<void> delete(String id) async {
    if (error != null) throw error!;
    docs.remove(id);
    _changes.add(null);
  }
}

class FakeSupplementRepository extends MemoryCollection<SupplementModel>
    implements SupplementRepository {
  FakeSupplementRepository()
      : super(SupplementModel.fromMap, (item) => item.toMap());

  final List<(String, int, String, bool)> updates = [];

  @override
  Future<void> updateTracking(
      String docId, int index, String doseKey, bool newValue) async {
    if (error != null) throw error!;
    updates.add((docId, index, doseKey, newValue));
    final data = docs[docId]!;
    final tracking = [
      for (final day in data['tracking'] as List) Map<String, bool>.from(day)
    ];
    tracking[index] = {...tracking[index], doseKey: newValue};
    docs[docId] = {...data, 'tracking': tracking};
    _changes.add(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeHealthSource implements HealthSource {
  HealthLink state = HealthLink.notLinked;
  HealthLink stateAfterLink = HealthLink.linked;
  int? stepCount = 4200;
  List<HealthReading> measured = const [];
  List<DailyTotal> totals = const [];
  bool hasFullAccess = true;
  int settingsOpened = 0;

  @override
  Future<List<DailyTotal>> dailyTotals(DateTime from, DateTime to) async =>
      totals;

  @override
  Future<bool> canReadAll() async => hasFullAccess;

  @override
  Future<HealthLink> check() async => state;

  @override
  Future<HealthLink> link() async => state = stateAfterLink;

  @override
  Future<int?> steps(DateTime from, DateTime to) async => stepCount;

  @override
  Future<List<HealthReading>> readings(DateTime from, DateTime to) async =>
      measured;

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

/// In-memory data behind a [TrackerController].
class FakeStores {
  final activities =
      MemoryCollection<ActivityModel>(ActivityModel.fromMap, (a) => a.toMap());
  final supplements = FakeSupplementRepository();
  final goals = MemoryCollection<Goal>(Goal.fromMap, (g) => g.toMap());
  final sessions = MemoryCollection<ActivitySession>(
      ActivitySession.fromMap, (s) => s.toMap());
  final readings =
      MemoryCollection<HealthReading>(HealthReading.fromMap, (r) => r.toMap());
  final hydration =
      MemoryCollection<HydrationPlan>(HydrationPlan.fromMap, (p) => p.toMap());
  final water =
      MemoryCollection<WaterIntake>(WaterIntake.fromMap, (w) => w.toMap());
  final health = FakeHealthSource();

  TrackerController tracker({DateTime Function()? clock}) => TrackerController(
        activityStore: activities,
        supplementStore: supplements,
        goalStore: goals,
        sessionStore: sessions,
        readingStore: readings,
        hydrationStore: hydration,
        waterStore: water,
        health: health,
        clock: clock,
      );
}

ActivityModel activity({
  String form = 'Walking',
  String timeOfDay = 'Morning',
  String customTime = '00:00',
  String duration = '0h 30m',
  List<int> days = allWeekdays,
}) =>
    ActivityModel(
      form: form,
      timeOfDay: timeOfDay,
      customTime: customTime,
      duration: duration,
      days: days,
      reminderBefore: false,
      reminderAfter: false,
      createdAt: DateTime(2026),
    );

Goal goal({
  GoalKind kind = GoalKind.walking,
  GoalRange range = GoalRange.daily,
  int target = 10000,
}) =>
    Goal(
      kind: kind,
      range: range,
      target: target,
      reminderBefore: false,
      reminderAfter: false,
      createdAt: DateTime(2026),
    );

ActivitySession session({
  String form = 'Walking',
  required DateTime at,
  Duration elapsed = const Duration(minutes: 10),
  int calories = 50,
}) =>
    ActivitySession(
        form: form, startedAt: at, elapsed: elapsed, calories: calories);

SupplementModel supplement({
  String name = 'Vitamin D',
  String frequency = 'Everyday',
  List<int> weekdays = allWeekdays,
  int days = 7,
  List<String> times = const ['8:00 AM'],
  DateTime? createdAt,
  bool isMedication = false,
  bool reminderBefore = false,
}) {
  final start = createdAt ?? DateTime.now();
  return SupplementModel(
    name: name,
    form: 'pill',
    isMedication: isMedication,
    dosageAmount: 1,
    dosageTimes: times.length,
    frequency: frequency,
    days: weekdays,
    duration: days,
    meal: 'With meal',
    timeOfDay: times,
    reminderBefore: reminderBefore,
    reminderAfter: false,
    tracking: [
      for (int d = 0; d < days; d++)
        {for (int i = 0; i < times.length; i++) 'dose_$i': false}
    ],
    createdAt: start,
    endDate: start.add(Duration(days: days)),
  );
}

void useScreenSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void setUpTestApp() {
  Get.testMode = true;
  SharedPreferences.setMockInitialValues({});
}
