import 'dart:async';
import 'dart:developer';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:onelook/data/models/activity_model.dart';
import 'package:onelook/data/models/activity_session.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/models/health_reading.dart';
import 'package:onelook/data/models/hydration_plan.dart';
import 'package:onelook/data/models/supplement_model.dart';
import 'package:onelook/data/models/today_dose_item.dart';
import 'package:onelook/data/models/water_intake.dart';
import 'package:onelook/data/repository/collections.dart';
import 'package:onelook/data/repository/supplement_repository.dart';
import 'package:onelook/data/repository/user_collection.dart';
import 'package:onelook/data/services/health_source.dart';
import 'package:onelook/data/utils/dose_schedule.dart';
import 'package:onelook/data/utils/health_week.dart';
import 'package:onelook/data/utils/progress.dart';

/// Keeps the signed-in user's data up to date for every screen.
class TrackerController extends GetxController {
  TrackerController({
    UserCollection<ActivityModel>? activityStore,
    SupplementRepository? supplementStore,
    UserCollection<Goal>? goalStore,
    UserCollection<ActivitySession>? sessionStore,
    UserCollection<HealthReading>? readingStore,
    UserCollection<HydrationPlan>? hydrationStore,
    UserCollection<WaterIntake>? waterStore,
    HealthSource? health,
    DateTime Function()? clock,
  })  : activityStore = activityStore ?? activityCollection(),
        supplementStore = supplementStore ?? SupplementRepository(),
        goalStore = goalStore ?? goalCollection(),
        sessionStore = sessionStore ?? sessionCollection(),
        readingStore = readingStore ?? readingCollection(),
        hydrationStore = hydrationStore ?? hydrationCollection(),
        waterStore = waterStore ?? waterCollection(),
        health = health ?? DeviceHealthSource(),
        _clock = clock ?? DateTime.now;

  final UserCollection<ActivityModel> activityStore;
  final SupplementRepository supplementStore;
  final UserCollection<Goal> goalStore;
  final UserCollection<ActivitySession> sessionStore;
  final UserCollection<HealthReading> readingStore;
  final UserCollection<HydrationPlan> hydrationStore;
  final UserCollection<WaterIntake> waterStore;
  final HealthSource health;
  final DateTime Function() _clock;

  final activities = <ActivityModel>[].obs;
  final supplements = <SupplementModel>[].obs;
  final goals = <Goal>[].obs;
  final sessions = <ActivitySession>[].obs;

  /// Empty until the user sets up hydration, then one plan.
  final hydrationPlans = <HydrationPlan>[].obs;
  final waterIntakes = <WaterIntake>[].obs;

  /// Typed in by the user.
  final loggedReadings = <HealthReading>[].obs;

  /// Read from the phone or watch.
  final measuredReadings = <HealthReading>[].obs;
  final healthLink = HealthLink.notLinked.obs;

  /// Steps so far in each period. A period is missing when steps can't be read.
  final steps = <GoalRange, int>{}.obs;

  /// The current time, refreshed every minute and when the app is reopened.
  late final Rx<DateTime> now = _clock().obs;

  final _loaded = <String>{}.obs;
  final loadError = false.obs;
  static const _collectionCount = 7;
  bool get isLoading => _loaded.length < _collectionCount && !loadError.value;

  /// What an empty list says: [text], unless the data isn't there (yet).
  String emptyMessage(String text) {
    if (loadError.value) {
      return "Your data couldn't be loaded. Pull down on Home to try again.";
    }
    return isLoading ? 'Loading…' : text;
  }

  final _subscriptions = <StreamSubscription<Object?>>[];
  Timer? _ticker;
  AppLifecycleListener? _lifecycle;

  /// True while a user is signed in.
  final isActive = false.obs;

  /// Starts following the signed-in user's data.
  void start() {
    if (isActive.value) stop();
    isActive.value = true;
    _follow('activities', activityStore, activities);
    _follow('supplements', supplementStore, supplements);
    _follow('goals', goalStore, goals);
    _follow('sessions', sessionStore, sessions);
    _follow('readings', readingStore, loggedReadings);
    _follow('hydration', hydrationStore, hydrationPlans);
    _follow('water', waterStore, waterIntakes);
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) => _tick());
    _lifecycle = AppLifecycleListener(onResume: refreshAll);
    now.value = _clock();
    unawaited(refreshHealth());
  }

  /// Forgets everything, so the next user never sees it.
  void stop() {
    isActive.value = false;
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
    _ticker?.cancel();
    _lifecycle?.dispose();
    _lifecycle = null;
    for (final list in <RxList<Object?>>[
      activities,
      supplements,
      goals,
      sessions,
      loggedReadings,
      measuredReadings,
      hydrationPlans,
      waterIntakes,
    ]) {
      list.clear();
    }
    steps.clear();
    _loaded.clear();
    loadError.value = false;
  }

  @override
  void onClose() {
    stop();
    super.onClose();
  }

  void _follow<T>(String name, UserCollection<T> store, RxList<T> target) {
    try {
      _subscriptions.add(store.watch().listen((items) {
        target.assignAll(items);
        _loaded.add(name);
      }, onError: (Object e) => _onLoadError(name, e)));
    } catch (e) {
      _onLoadError(name, e);
    }
  }

  void _onLoadError(String name, Object error) {
    log('Loading $name failed: $error');
    loadError.value = true;
  }

  void _tick() {
    final isNewDay = !isSameDay(now.value, _clock());
    now.value = _clock();
    // Yesterday's steps don't count for today.
    if (isNewDay && isActive.value) unawaited(refreshHealth());
  }

  Future<void> refreshAll() async {
    // A Firestore listener ends with its first error.
    if (loadError.value && isActive.value) return start();
    now.value = _clock();
    await refreshHealth();
  }

  Future<void> refreshHealth() async {
    final link = await health.check();
    if (!isActive.value) return;
    healthLink.value = link;
    if (link != HealthLink.linked) {
      steps.clear();
      measuredReadings.clear();
      return;
    }
    final to = _clock();
    final counts = <GoalRange, int>{};
    for (final range in GoalRange.values) {
      final count = await health.steps(range.startOf(to), to);
      if (count != null) counts[range] = count;
    }
    if (!isActive.value) return;
    steps.assignAll(counts);
    // Reading weeks of measurements takes a while.
    final readings =
        await health.readings(to.subtract(const Duration(days: 30)), to);
    if (!isActive.value) return;
    measuredReadings.assignAll(readings);
  }

  Future<HealthLink> linkHealth() async {
    healthLink.value = await health.link();
    await refreshHealth();
    return healthLink.value;
  }

  List<TodayDoseItem> get todayDoses => [
        for (final supplement in supplements)
          ...dosesForDay(supplement.id, supplement, now.value),
      ]..sort(compareDoses);

  List<ActivityProgress> get todayActivities =>
      activityProgress(activities, sessions, now.value);

  List<GoalProgress> get goalProgressList => [
        for (final goal in goals)
          goalProgress(goal, sessions, steps, now.value),
      ];

  HydrationPlan? get hydrationPlan => hydrationPlans.firstOrNull;

  /// Newest first.
  List<WaterIntake> get todayWater => [
        for (final intake in waterIntakes)
          if (isSameDay(intake.takenAt, now.value)) intake,
      ]..sort((a, b) => b.takenAt.compareTo(a.takenAt));

  int get waterTodayMl =>
      todayWater.fold(0, (sum, intake) => sum + intake.amountMl);

  /// Null until the user sets up hydration.
  HydrationProgress? get hydration {
    final plan = hydrationPlan;
    return plan == null ? null : HydrationProgress(plan, waterTodayMl);
  }

  List<HealthReading> get readings => [...loggedReadings, ...measuredReadings];

  HealthReading? latestReading(HealthMetric metric) =>
      readings.where((r) => r.metric == metric).fold<HealthReading?>(
          null,
          (latest, r) =>
              latest == null || r.takenAt.isAfter(latest.takenAt) ? r : latest);

  HealthWeek healthWeek(HealthMetric metric, DateTime weekStart) =>
      HealthWeek.from(metric, readings, weekStart);
}
