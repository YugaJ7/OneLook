import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onelook/controllers/user_controller.dart';
import 'package:onelook/data/models/activity_model.dart';
import 'package:onelook/data/models/supplement_model.dart';
import 'package:onelook/data/repository/activity_repository.dart';
import 'package:onelook/data/repository/auth_repository.dart';
import 'package:onelook/data/repository/supplement_repository.dart';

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
}

class FakeUserController extends GetxController implements UserController {
  final name = ''.obs;

  @override
  String get userName => name.value;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeSupplementRepository extends Fake implements SupplementRepository {
  final Map<String, SupplementModel> supplements = {};
  final List<(String, int, String, bool)> updates = [];
  Object? error;

  @override
  Future<void> addSupplement(String userId, SupplementModel supplement) async {
    supplements['doc-${supplements.length}'] = supplement;
  }

  @override
  Future<List<Map<String, dynamic>>> getActiveSupplements() async => [
        for (final entry in supplements.entries)
          {'docId': entry.key, 'supplement': entry.value}
      ];

  @override
  Future<void> updateTracking(
      String docId, int index, String doseKey, bool newValue) async {
    if (error != null) throw error!;
    updates.add((docId, index, doseKey, newValue));
  }
}

class FakeActivityRepository extends Fake implements ActivityRepository {
  final List<ActivityModel> activities = [];
  Duration delay = Duration.zero;

  @override
  Future<void> addActivity(String userId, ActivityModel activity) async {
    activities.add(activity);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }
}

SupplementModel supplement({
  String name = 'Vitamin D',
  String frequency = 'Everyday',
  int days = 7,
  List<String> times = const ['8:00 AM'],
  DateTime? createdAt,
}) {
  final start = createdAt ?? DateTime.now();
  return SupplementModel(
    name: name,
    form: 'pill',
    dosageAmount: 1,
    dosageTimes: times.length,
    frequency: frequency,
    duration: days,
    meal: 'With meal',
    timeOfDay: times,
    reminderBefore: false,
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
  GoogleFonts.config.allowRuntimeFetching = false;
  Get.testMode = true;
}
