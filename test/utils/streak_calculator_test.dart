import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/utils/streak_calculator.dart';

MoodEntry _entry(String dateKey, [int mood = 3]) {
  final dt = DateTime.parse(dateKey);
  return MoodEntry(
    dateKey: dateKey,
    mood: mood,
    createdAt: dt,
    updatedAt: dt,
  );
}

void main() {
  final today = DateTime(2026, 11, 25, 14, 0);

  group('StreakCalculator', () {
    test('returns zeroes when entries list is empty', () {
      expect(StreakCalculator.currentStreak(const [], now: today), 0);
      expect(StreakCalculator.longestStreak(const []), 0);
      final info = StreakCalculator.summarize(const [], now: today);
      expect(info.totalEntries, 0);
      expect(info.checkedInToday, isFalse);
    });

    test('counts consecutive streak ending today', () {
      final entries = [
        _entry('2026-11-23'),
        _entry('2026-11-24'),
        _entry('2026-11-25'),
      ];
      expect(StreakCalculator.currentStreak(entries, now: today), 3);
      expect(StreakCalculator.longestStreak(entries), 3);
      expect(
        StreakCalculator.summarize(entries, now: today).checkedInToday,
        isTrue,
      );
    });

    test('preserves active streak through yesterday when today is pending', () {
      final entries = [
        _entry('2026-11-22'),
        _entry('2026-11-23'),
        _entry('2026-11-24'),
      ];
      expect(StreakCalculator.currentStreak(entries, now: today), 3);
      expect(
        StreakCalculator.summarize(entries, now: today).checkedInToday,
        isFalse,
      );
    });

    test('resets current streak to 0 when gap exceeds 1 day', () {
      final entries = [
        _entry('2026-11-20'),
        _entry('2026-11-21'),
        _entry('2026-11-22'),
      ];
      expect(StreakCalculator.currentStreak(entries, now: today), 0);
      expect(StreakCalculator.longestStreak(entries), 3);
    });

    test('longestStreak finds max historical streak despite unsorted input', () {
      final entries = [
        _entry('2026-11-25'),
        _entry('2026-11-10'),
        _entry('2026-11-12'),
        _entry('2026-11-11'),
        _entry('2026-11-13'),
        _entry('2026-11-24'),
      ];
      expect(StreakCalculator.longestStreak(entries), 4);
      expect(StreakCalculator.currentStreak(entries, now: today), 2);
    });

    test('ignores duplicate date entries in longestStreak', () {
      final entries = [
        _entry('2026-11-24'),
        _entry('2026-11-24'),
        _entry('2026-11-25'),
      ];
      expect(StreakCalculator.longestStreak(entries), 2);
    });
  });
}
