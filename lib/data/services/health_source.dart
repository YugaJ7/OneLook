import 'dart:developer';

import 'package:get/get.dart';
import 'package:health/health.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/models/health_reading.dart';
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
  static final _allTypes = [
    HealthDataType.STEPS,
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
