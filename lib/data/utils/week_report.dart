import 'package:flutter/services.dart';
import 'package:onelook/data/models/health_metric.dart';
import 'package:onelook/data/models/health_reading.dart';
import 'package:onelook/data/utils/health_week.dart';
import 'package:onelook/data/utils/number_label.dart';
import 'package:onelook/data/utils/week_label.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

const _dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

String _formatDay(HealthMetric metric, DayValue? day) {
  if (day == null) return 'No data';
  return switch (metric) {
    HealthMetric.ecg =>
      day.value == HealthReading.ecgNormal ? 'Normal' : 'Irregular',
    HealthMetric.bloodPressure =>
      '${formatNumber(day.value)} / ${day.second == null ? '-' : formatNumber(day.second!)} ${metric.unit}',
    _ => '${formatNumber(day.value)} ${metric.unit}',
  };
}

/// The week's average with its unit, or "No data".
String formatWeekAverage(HealthWeek week) {
  if (week.metric == HealthMetric.ecg) {
    final recorded = week.days.whereType<DayValue>().length;
    final irregular = week.days
        .whereType<DayValue>()
        .where((d) => d.value != HealthReading.ecgNormal)
        .length;
    if (recorded == 0) return 'No data';
    return '$recorded/7 days recorded ($irregular irregular)';
  }
  final avg = week.average;
  if (avg == null) return 'No data';
  if (week.metric == HealthMetric.bloodPressure) {
    final seconds =
        week.days.map((d) => d?.second).whereType<double>().toList();
    if (seconds.isEmpty) return '${formatNumber(avg)} ${week.metric.unit}';
    final avgSecond = seconds.reduce((a, b) => a + b) / seconds.length;
    return '${formatNumber(avg)} / ${formatNumber(avgSecond)} ${week.metric.unit}';
  }
  return '${formatNumber(avg)} ${week.metric.unit}';
}

String _asciiRange(DateTime start) =>
    weekTitle(start).replaceAll('\u2013', '-');

/// Plain-text weekly report used as the e-mail body.
String buildWeekReportText(DateTime weekStart, List<HealthWeek> weeks) {
  final buffer = StringBuffer()
    ..writeln('OneLook Weekly Health Report')
    ..writeln('Week: ${_asciiRange(weekStart)} (${weekRange(weekStart)})')
    ..writeln();

  for (final week in weeks) {
    buffer
      ..writeln('${week.metric.title} (${week.metric.unitName})')
      ..writeln('Weekly average: ${formatWeekAverage(week)}');
    for (int i = 0; i < 7; i++) {
      buffer.writeln(
          '  ${_dayNames[i]}: ${_formatDay(week.metric, week.days[i])}');
    }
    buffer.writeln();
  }
  return buffer.toString().trimRight();
}

// The fonts built into PDF readers lack characters such as the en dash.
Future<pw.Font> _loadFont(String weight) async =>
    pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-$weight.ttf'));

/// PDF file bytes for the weekly report.
Future<Uint8List> buildWeekReportPdf(
    DateTime weekStart, List<HealthWeek> weeks) async {
  final doc = pw.Document(
    theme: pw.ThemeData.withFont(
      base: await _loadFont('Regular'),
      bold: await _loadFont('Bold'),
    ),
  );
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (context) => [
        pw.Text(
          'OneLook Weekly Health Report',
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Week: ${weekTitle(weekStart)} (${weekRange(weekStart)})',
          style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
        ),
        pw.SizedBox(height: 16),
        for (final week in weeks) ...[
          pw.Text(
            week.metric.title,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            'Weekly average: ${formatWeekAverage(week)}',
            style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headerStyle:
                pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
            cellStyle: const pw.TextStyle(fontSize: 10),
            headers: _dayNames,
            data: [
              [
                for (int i = 0; i < 7; i++)
                  _formatDay(week.metric, week.days[i]),
              ],
            ],
          ),
          pw.SizedBox(height: 14),
        ],
      ],
    ),
  );
  return doc.save();
}
