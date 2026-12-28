import 'dart:developer';

import 'package:get/get.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/data/models/goal.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/models/health_reading.dart';
import 'package:onelook/data/services/health_source.dart';
import 'package:onelook/data/utils/firestore_write.dart';
import 'package:onelook/data/utils/health_week.dart';
import 'package:onelook/data/utils/week_label.dart';
import 'package:onelook/data/utils/week_report.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class ProgressController extends GetxController {
  final TrackerController _tracker = Get.find();

  late final Rx<DateTime> weekStart = _currentWeek.obs;

  /// The current week when [weekStart] was last checked against it.
  late DateTime _knownWeek = _currentWeek;
  Worker? _worker;

  DateTime get _currentWeek => GoalRange.weekly.startOf(_tracker.now.value);

  @override
  void onInit() {
    super.onInit();
    _knownWeek = _currentWeek;
    _worker = ever(_tracker.now, (_) => _followWeek());
  }

  @override
  void onClose() {
    _worker?.dispose();
    super.onClose();
  }

  // Moves on with the calendar, unless another week was chosen.
  void _followWeek() {
    if (_currentWeek == _knownWeek) return;
    if (weekStart.value == _knownWeek) weekStart.value = _currentWeek;
    _knownWeek = _currentWeek;
  }

  void showCurrentWeek() => weekStart.value = _currentWeek;

  final isDownloading = false.obs;
  final isEmailing = false.obs;

  /// This week and the 12 weeks before it, oldest first.
  List<DateTime> get weeks {
    final current = _currentWeek;
    return [
      for (int i = 12; i >= 0; i--)
        DateTime(current.year, current.month, current.day - 7 * i),
    ];
  }

  void select(DateTime start) => weekStart.value = start;

  HealthWeek week(HealthMetric metric) =>
      _tracker.healthWeek(metric, weekStart.value);

  /// What the user typed in for the selected week, newest first. Readings from
  /// Health Connect can't be changed here.
  List<HealthReading> loggedReadings(HealthMetric metric) => _tracker
      .loggedReadings
      .where((r) =>
          r.metric == metric &&
          GoalRange.weekly.startOf(r.takenAt) == weekStart.value)
      .toList()
    ..sort((a, b) => b.takenAt.compareTo(a.takenAt));

  Future<void> deleteReading(HealthReading reading) async {
    // Still being saved.
    if (reading.id.isEmpty) return;
    try {
      await confirmWrite(_tracker.readingStore.delete(reading.id));
    } catch (e) {
      log('Failed to delete reading: $e');
      Get.snackbar('Error', "Couldn't save your changes. Please try again.");
    }
  }

  bool get hasAnyData => HealthMetric.values.any((m) => !week(m).isEmpty);

  bool get isWatchLinked => _tracker.healthLink.value == HealthLink.linked;

  List<HealthWeek> get _allWeeks =>
      [for (final m in HealthMetric.values) week(m)];

  String _isoDate(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  Future<void> downloadReport() async {
    if (isDownloading.value) return;
    isDownloading.value = true;
    try {
      final start = weekStart.value;
      final bytes = await buildWeekReportPdf(start, _allWeeks);
      final name = 'onelook-report-${_isoDate(start)}.pdf';
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'application/pdf')],
          // Android and iOS ignore the name of in-memory files.
          fileNameOverrides: [name],
          subject: 'OneLook Weekly Report (${weekRange(start)})',
        ),
      );
    } catch (e) {
      log('PDF report share failed: $e');
      Get.snackbar('Error', "Couldn't create the PDF report.");
    } finally {
      isDownloading.value = false;
    }
  }

  Future<void> emailReport() async {
    if (isEmailing.value) return;
    isEmailing.value = true;
    try {
      final start = weekStart.value;
      final subject = 'OneLook Weekly Report (${weekRange(start)})';
      final body = buildWeekReportText(start, _allWeeks);
      final uri = Uri(
        scheme: 'mailto',
        query:
            'subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}',
      );
      final launched = await launchUrl(uri);
      if (!launched) {
        Get.snackbar('Error', 'No e-mail app available on this device.');
      }
    } catch (e) {
      log('Email report failed: $e');
      Get.snackbar('Error', "Couldn't open your e-mail app.");
    } finally {
      isEmailing.value = false;
    }
  }
}
