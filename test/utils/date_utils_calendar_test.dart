import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/utils/date_utils.dart';

void main() {
  group('MoodDateUtils calendar & formatting', () {
    test('daysInMonth covers all 12 months in leap and non-leap years', () {
      const nonLeap = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
      for (var m = 1; m <= 12; m++) {
        expect(MoodDateUtils.daysInMonth(2026, m), nonLeap[m - 1]);
      }
      expect(MoodDateUtils.daysInMonth(2024, 2), 29);
      expect(MoodDateUtils.daysInMonth(2000, 2), 29);
      expect(MoodDateUtils.daysInMonth(2100, 2), 28);
    });

    test('addDays crosses year boundary forwards and backwards', () {
      expect(
        MoodDateUtils.addDays(DateTime(2026, 12, 31), 1),
        DateTime(2027, 1, 1),
      );
      expect(
        MoodDateUtils.addDays(DateTime(2026, 1, 1), -1),
        DateTime(2025, 12, 31),
      );
    });

    test('startOfMonth sets day to 1 and strips time components', () {
      expect(
        MoodDateUtils.startOfMonth(DateTime(2026, 11, 25, 22, 45)),
        DateTime(2026, 11, 1),
      );
    });

    test('trailingDateKeys returns 30 ordered keys across month rollover', () {
      final keys = MoodDateUtils.trailingDateKeys(
        30,
        anchor: DateTime(2026, 11, 25),
      );
      expect(keys.length, 30);
      expect(keys.first, '2026-10-27');
      expect(keys.last, '2026-11-25');
    });

    test('greetingForHour covers morning, afternoon, and evening across 24 hours', () {
      expect(MoodDateUtils.greetingForHour(0), 'Good morning');
      expect(MoodDateUtils.greetingForHour(11), 'Good morning');
      expect(MoodDateUtils.greetingForHour(12), 'Good afternoon');
      expect(MoodDateUtils.greetingForHour(16), 'Good afternoon');
      expect(MoodDateUtils.greetingForHour(17), 'Good evening');
      expect(MoodDateUtils.greetingForHour(23), 'Good evening');
      expect(MoodDateUtils.greetingForHour(-5), 'Good morning');
      expect(MoodDateUtils.greetingForHour(99), 'Good evening');
    });

    test('weekday labels clamp invalid weekday numbers cleanly', () {
      expect(MoodDateUtils.weekdayShortLabel(0), 'Mon');
      expect(MoodDateUtils.weekdayShortLabel(9), 'Sun');
      expect(MoodDateUtils.weekdayFullLabel(0), 'Monday');
      expect(MoodDateUtils.weekdayFullLabel(9), 'Sunday');
    });

    test('monthYearLabel, shortDateLabel, and fullDateLabel format consistently', () {
      final date = DateTime(2026, 11, 25);
      expect(MoodDateUtils.monthYearLabel(date), 'November 2026');
      expect(MoodDateUtils.shortDateLabel(date), 'Nov 25');
      expect(MoodDateUtils.fullDateLabel(date), 'Wed, Nov 25, 2026');
    });
  });
}
