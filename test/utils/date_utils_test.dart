import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/utils/date_utils.dart';

void main() {
  group('MoodDateUtils', () {
    test('formatDateKey pads year, month, and day with zeroes', () {
      expect(MoodDateUtils.formatDateKey(DateTime(2026, 1, 5)), '2026-01-05');
      expect(
        MoodDateUtils.formatDateKey(DateTime(2026, 11, 25, 23, 59)),
        '2026-11-25',
      );
    });

    test('parseDateKey restores local midnight DateTime', () {
      expect(
        MoodDateUtils.parseDateKey('2026-11-25'),
        DateTime(2026, 11, 25),
      );
      expect(
        () => MoodDateUtils.parseDateKey('bad-date'),
        throwsFormatException,
      );
    });

    test('isSameDay ignores time-of-day differences', () {
      final morning = DateTime(2026, 11, 25, 7, 15);
      final night = DateTime(2026, 11, 25, 23, 55);
      final nextDay = DateTime(2026, 11, 26, 0, 1);
      expect(MoodDateUtils.isSameDay(morning, night), isTrue);
      expect(MoodDateUtils.isSameDay(morning, nextDay), isFalse);
    });

    test('daysBetween computes exact calendar days', () {
      expect(
        MoodDateUtils.daysBetween(
          DateTime(2026, 11, 20, 22, 0),
          DateTime(2026, 11, 25, 6, 0),
        ),
        5,
      );
      expect(
        MoodDateUtils.daysBetween(
          DateTime(2026, 11, 25),
          DateTime(2026, 11, 23),
        ),
        -2,
      );
    });

    test('addDays handles month and leap year boundaries', () {
      expect(
        MoodDateUtils.addDays(DateTime(2024, 2, 28), 1),
        DateTime(2024, 2, 29),
      );
      expect(
        MoodDateUtils.addDays(DateTime(2026, 11, 30), 2),
        DateTime(2026, 12, 2),
      );
    });

    test('daysInMonth handles leap February and 30/31-day months', () {
      expect(MoodDateUtils.daysInMonth(2024, 2), 29);
      expect(MoodDateUtils.daysInMonth(2026, 2), 28);
      expect(MoodDateUtils.daysInMonth(2026, 11), 30);
      expect(MoodDateUtils.daysInMonth(2026, 12), 31);
    });

    test('trailingDateKeys returns ordered inclusive date keys', () {
      final keys = MoodDateUtils.trailingDateKeys(
        4,
        anchor: DateTime(2026, 11, 25),
      );
      expect(keys, ['2026-11-22', '2026-11-23', '2026-11-24', '2026-11-25']);
      expect(MoodDateUtils.trailingDateKeys(0), isEmpty);
    });

    test('weekday labels cover Monday through Sunday', () {
      expect(MoodDateUtils.weekdayShortLabel(1), 'Mon');
      expect(MoodDateUtils.weekdayShortLabel(7), 'Sun');
      expect(MoodDateUtils.weekdayFullLabel(1), 'Monday');
      expect(MoodDateUtils.weekdayFullLabel(5), 'Friday');
      expect(MoodDateUtils.weekdayFullLabel(7), 'Sunday');
    });

    test('relativeDayLabel formats Today, Yesterday, Tomorrow, and dates', () {
      final now = DateTime(2026, 11, 25, 14, 0);
      expect(MoodDateUtils.relativeDayLabel(now, now: now), 'Today');
      expect(
        MoodDateUtils.relativeDayLabel(DateTime(2026, 11, 24), now: now),
        'Yesterday',
      );
      expect(
        MoodDateUtils.relativeDayLabel(DateTime(2026, 11, 26), now: now),
        'Tomorrow',
      );
      expect(
        MoodDateUtils.relativeDayLabel(DateTime(2026, 11, 20), now: now),
        MoodDateUtils.fullDateLabel(DateTime(2026, 11, 20)),
      );
    });
  });
}
