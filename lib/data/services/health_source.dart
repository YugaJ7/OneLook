import 'dart:developer';

import 'package:get/get.dart';
import 'package:health/health.dart';
import 'package:onelook/data/models/daily_total.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/models/health_reading.dart';
import 'package:onelook/data/utils/sleep.dart';
import 'package:url_launcher/url_launcher.dart';

enum HealthLink {
  /// This phone has no Health Connect or Apple Health.
  unavailable,

  /// The user hasn't let the app read anything yet.
  notLinked,
  linked,
}

/// Steps and vital signs measured by the phone or a watch.
abstract interface class HealthSource {
  Future<HealthLink> check();

  /// Asks the user for access. Returns the state afterwards.
  Future<HealthLink> link();

  /// Null when steps can't be read.
  Future<int?> steps(DateTime from, DateTime to);

  Future<List<HealthReading>> readings(DateTime from, DateTime to);

  /// Fitness, sleep and water of each day from [from] on, which must be
  /// midnight. What can't be read is left out.
  Future<List<DailyTotal>> dailyTotals(DateTime from, DateTime to);

  /// False when the user allowed only part of what the app can use.
  Future<bool> canReadAll();

  /// Opens the app where the user manages access. False if there is none.
  Future<bool> openSettings();
}

/// Reads Health Connect on Android and Apple Health on iOS, which is where
/// watches of all brands put their data.
class DeviceHealthSource implements HealthSource {
  final Health _health = Health();
  bool _isConfigured = false;

  static const _metricTypes = {
    HealthDataType.RESPIRATORY_RATE: HealthMetric.breathRate,
    HealthDataType.HEART_RATE: HealthMetric.heartRate,
    HealthDataType.BODY_TEMPERATURE: HealthMetric.temperature,
  };
  static const _pressureTypes = [
    HealthDataType.BLOOD_PRESSURE_SYSTOLIC,
    HealthDataType.BLOOD_PRESSURE_DIASTOLIC,
  ];

  // Health Connect and Apple Health name these differently.
  static final _distanceType = GetPlatform.isIOS
      ? HealthDataType.DISTANCE_WALKING_RUNNING
      : HealthDataType.DISTANCE_DELTA;
  static final _sleepTypes = GetPlatform.isIOS
      ? const [
          HealthDataType.SLEEP_ASLEEP,
          HealthDataType.SLEEP_LIGHT,
          HealthDataType.SLEEP_DEEP,
          HealthDataType.SLEEP_REM,
        ]
      : const [HealthDataType.SLEEP_SESSION];

  // A session lasts from going to bed to getting up. Apple Health has no
  // sessions, only the time asleep.
  static final _awakeTypes = GetPlatform.isIOS
      ? const <HealthDataType>[]
      : const [
          HealthDataType.SLEEP_AWAKE,
          HealthDataType.SLEEP_AWAKE_IN_BED,
          HealthDataType.SLEEP_OUT_OF_BED,
        ];

  /// The unit of each type, as a factor to the one in [HealthTotal].
  static final _totalTypes = {
    HealthDataType.STEPS: (HealthTotal.steps, 1.0),
    _distanceType: (HealthTotal.distance, 1 / 1000),
    HealthDataType.ACTIVE_ENERGY_BURNED: (HealthTotal.calories, 1.0),
    HealthDataType.WATER: (HealthTotal.water, 1000.0),
  };
  static final _allTypes = [
    ..._totalTypes.keys,
    ..._sleepTypes,
    ..._metricTypes.keys,
    ..._pressureTypes,
  ];

  Future<bool> _isAvailable() async {
    if (!GetPlatform.isMobile) return false;
    if (!_isConfigured) {
      await _health.configure();
      _isConfigured = true;
    }
    if (GetPlatform.isIOS) return true;
    return await _health.getHealthConnectSdkStatus() ==
        HealthConnectSdkStatus.sdkAvailable;
  }

  // The user may allow some types and not others. iOS never tells (null).
  Future<bool> _canRead(HealthDataType type) async =>
      await _health.hasPermissions([type]) ?? true;

  @override
  Future<HealthLink> check() async {
    try {
      if (!await _isAvailable()) return HealthLink.unavailable;
      for (final type in _allTypes) {
        if (await _canRead(type)) return HealthLink.linked;
      }
      return HealthLink.notLinked;
    } catch (e) {
      log('Health check failed: $e');
      return HealthLink.unavailable;
    }
  }

  @override
  Future<HealthLink> link() async {
    try {
      if (await _isAvailable()) await _health.requestAuthorization(_allTypes);
    } catch (e) {
      log('Health authorization failed: $e');
    }
    return check();
  }

  @override
  Future<bool> canReadAll() async {
    try {
      if (!await _isAvailable()) return false;
      // iOS only tells whether it has asked for everything yet.
      if (GetPlatform.isIOS) {
        return await _health.getRequestStatusForAuthorization(_allTypes) !=
            HealthAuthorizationRequestStatus.shouldRequest;
      }
      return await _health.hasPermissions(_allTypes) ?? false;
    } catch (e) {
      log('Checking health access failed: $e');
      return false;
    }
  }

  @override
  Future<int?> steps(DateTime from, DateTime to) async {
    try {
      if (!await _isAvailable() || !await _canRead(HealthDataType.STEPS)) {
        return null;
      }
      return await _health.getTotalStepsInInterval(from, to);
    } catch (e) {
      log('Reading steps failed: $e');
      return null;
    }
  }

  @override
  Future<List<HealthReading>> readings(DateTime from, DateTime to) async {
    try {
      if (!await _isAvailable()) return const [];
      final types = [
        for (final type in [..._metricTypes.keys, ..._pressureTypes])
          if (await _canRead(type)) type,
      ];
      if (types.isEmpty) return const [];
      final points = await _health.getHealthDataFromTypes(
          types: types, startTime: from, endTime: to);
      return _toReadings(points);
    } catch (e) {
      log('Reading health data failed: $e');
      return const [];
    }
  }

  @override
  Future<List<DailyTotal>> dailyTotals(DateTime from, DateTime to) async {
    if (!await _isLinked()) return const [];
    return [
      for (final type in _totalTypes.keys) ...await _totalsOf(type, from, to),
      ...await _sleep(from, to),
    ];
  }

  Future<bool> _isLinked() async => await check() == HealthLink.linked;

  // One type that fails shouldn't hide the others.
  Future<List<DailyTotal>> _totalsOf(
      HealthDataType type, DateTime from, DateTime to) async {
    try {
      if (!await _canRead(type)) return const [];
      final (kind, factor) = _totalTypes[type]!;
      final points = await _health.getHealthIntervalDataFromTypes(
        startDate: from,
        endDate: to,
        types: [type],
        interval: Duration.secondsPerDay,
      );
      return [
        for (final point in points)
          if (_number(point) case final value?)
            DailyTotal(kind, _dayOf(point.dateFrom), value * factor),
      ];
    } catch (e) {
      log('Reading ${type.name} per day failed: $e');
      return const [];
    }
  }

  // Days are 24 hours here, so they start an hour off once the clocks change.
  static DateTime _dayOf(DateTime start) {
    final noon = start.toLocal().add(const Duration(hours: 12));
    return DateTime(noon.year, noon.month, noon.day);
  }

  Future<List<DailyTotal>> _sleep(DateTime from, DateTime to) async {
    try {
      final types = [
        for (final type in _sleepTypes)
          if (await _canRead(type)) type,
      ];
      if (types.isEmpty) return const [];
      final points = await _health.getHealthDataFromTypes(
        types: [...types, ..._awakeTypes],
        // The first night began the evening before.
        startTime: from.subtract(const Duration(hours: 12)),
        endTime: to,
      );
      List<TimeSpan> spans({required bool isAwake}) => [
            for (final p in points)
              if (_awakeTypes.contains(p.type) == isAwake)
                (from: p.dateFrom, to: p.dateTo),
          ];
      final nights =
          sleepPerDay(spans(isAwake: false), awake: spans(isAwake: true));
      return nights.where((night) => !night.day.isBefore(from)).toList();
    } catch (e) {
      log('Reading sleep failed: $e');
      return const [];
    }
  }

  static double? _number(HealthDataPoint point) {
    final value = point.value;
    return value is NumericHealthValue ? value.numericValue.toDouble() : null;
  }

  static List<HealthReading> _toReadings(List<HealthDataPoint> points) {
    // The two halves of a blood pressure reading share their time.
    final diastolic = {
      for (final p in points)
        if (p.type == HealthDataType.BLOOD_PRESSURE_DIASTOLIC)
          p.dateFrom: _number(p),
    };
    final readings = <HealthReading>[];
    for (final point in points) {
      final isPressure = point.type == HealthDataType.BLOOD_PRESSURE_SYSTOLIC;
      final metric =
          isPressure ? HealthMetric.bloodPressure : _metricTypes[point.type];
      final value = _number(point);
      if (metric == null || value == null) continue;
      readings.add(HealthReading(
        metric: metric,
        value: value,
        secondValue: isPressure ? diastolic[point.dateFrom] : null,
        takenAt: point.dateFrom,
      ));
    }
    return readings;
  }

  @override
  Future<bool> openSettings() async {
    if (GetPlatform.isIOS) return launchUrl(Uri.parse('x-apple-health://'));
    if (!GetPlatform.isAndroid) return false;
    await _health.installHealthConnect();
    return true;
  }
}
