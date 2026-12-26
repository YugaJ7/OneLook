import 'package:flutter_test/flutter_test.dart';
import 'package:onelook/data/utils/dose_schedule.dart';
import 'package:onelook/data/utils/firestore_write.dart';
import 'package:onelook/data/utils/time_formatter.dart';
import 'package:onelook/data/utils/time_parser.dart';

import '../support/fakes.dart';

void main() {
  // 2026-06-01 is a Monday.
  final monday = DateTime(2026, 6, 1, 10);

  List<int> dueDays(String frequency, {int days = 7}) {
    final model =
        supplement(frequency: frequency, days: days, createdAt: monday);
    return [
      for (int d = -1; d <= days + 1; d++)
        if (dosesForDay('doc', model, DateTime(2026, 6, 1 + d, 9)).isNotEmpty) d
    ];
  }

  group('dosesForDay', () {
    test('returns nothing before the first or after the last tracked day', () {
      expect(dueDays('Everyday'), [0, 1, 2, 3, 4, 5, 6]);
    });

    test('follows the chosen frequency', () {
      expect(dueDays('Weekdays'), [0, 1, 2, 3, 4]);
      expect(dueDays('Weekends'), [5, 6]);
      expect(dueDays('Every other day'), [0, 2, 4, 6]);
    });

    test('returns one item per dose time', () {
      final model =
          supplement(times: ['8:00 AM', '8:00 PM'], createdAt: monday);
      final doses = dosesForDay('doc', model, monday);
      expect(doses.map((d) => (d.doseIndex, d.time)),
          [(0, '8:00 AM'), (1, '8:00 PM')]);
    });
  });

  test('sorts checked doses last, then by time, unreadable times last', () {
    final model = supplement(
        times: ['Custom', '8:00 PM', '12:00 PM', '8:00 AM'], createdAt: monday);
    final doses = dosesForDay('doc', model, monday);
    final sorted = [
      doses[0],
      doses[1],
      doses[2],
      doses[3].copyWith(isChecked: true)
    ]..sort(compareDoses);
    expect(sorted.map((d) => d.time),
        ['12:00 PM', '8:00 PM', 'Custom', '8:00 AM']);
  });

  test('parses every time the formatter can produce', () {
    for (int minutes = 0; minutes < 24 * 60; minutes++) {
      final text = TimeFormatter.toAmPm(minutes ~/ 60, minutes % 60);
      expect(tryParseMinutesOfDay(text), minutes, reason: text);
    }
  });

  test('returns null for text that is not a time', () {
    for (final text in ['Custom', '', '13:00 PM', '0:30 AM', '8:75 AM']) {
      expect(tryParseMinutesOfDay(text), isNull, reason: text);
    }
  });

  group('confirmWrite', () {
    const timeout = Duration(milliseconds: 20);

    test('is true once the server confirms', () async {
      expect(await confirmWrite(Future.value(), timeout: timeout), isTrue);
    });

    test('is false while offline', () async {
      final pending = Future<void>.delayed(const Duration(milliseconds: 60));
      expect(await confirmWrite(pending, timeout: timeout), isFalse);
    });

    test('passes a rejected write on', () {
      expect(confirmWrite(Future.error(Exception('denied')), timeout: timeout),
          throwsException);
    });
  });
}
