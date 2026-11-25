import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/utils/streak_calculator.dart';

MoodEntry _e(String key, [int mood = 4]) {
  final d = DateTime.parse(key);
  return MoodEntry(dateKey: key, mood: mood, createdAt: d, updatedAt: d);
}

void main() {
  group('StreakCalculator edge cases', () {
    test('handles single entry logged today', () {
      final now = DateTime(2026, 11, 25);
      final info = StreakCalculator.summarize([_e('2026-11-25')], now: now);
      expect(info.currentStreak, 1);
      expect(info.longestStreak, 1);
      expect(info.checkedInToday, isTrue);
    });

    test('handles single entry logged yesterday', () {
      final now = DateTime(2026, 11, 25);
      final info = StreakCalculator.summarize([_e('2026-11-24')], now: now);
      expect(info.currentStreak, 1);
      expect(info.longestStreak, 1);
      expect(info.checkedInToday, isFalse);
    });

    test('crosses month boundary Oct 30 to Nov 2 cleanly', () {
      final now = DateTime(2026, 11, 2);
      final entries = [
        _e('2026-10-30'),
        _e('2026-10-31'),
        _e('2026-11-01'),
        _e('2026-11-02'),
      ];
      expect(StreakCalculator.currentStreak(entries, now: now), 4);
      expect(StreakCalculator.longestStreak(entries), 4);
    });

    test('crosses year boundary Dec 30 to Jan 2 cleanly', () {
      final now = DateTime(2027, 1, 2);
      final entries = [
        _e('2026-12-30'),
        _e('2026-12-31'),
        _e('2027-01-01'),
        _e('2027-01-02'),
      ];
      expect(StreakCalculator.currentStreak(entries, now: now), 4);
      expect(StreakCalculator.longestStreak(entries), 4);
    });

    test('crosses leap-day Feb 28 -> Feb 29 -> Mar 1 in 2024', () {
      final now = DateTime(2024, 3, 1);
      final entries = [
        _e('2024-02-28'),
        _e('2024-02-29'),
        _e('2024-03-01'),
      ];
      expect(StreakCalculator.currentStreak(entries, now: now), 3);
    });

    test('tracks 30-day unbroken streak accurately', () {
      final anchor = DateTime(2026, 11, 25);
      final entries = List.generate(30, (i) {
        final d = anchor.subtract(Duration(days: i));
        final key =
            '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
        return _e(key, (i % 5) + 1);
      });
      final info = StreakCalculator.summarize(entries, now: anchor);
      expect(info.currentStreak, 30);
      expect(info.longestStreak, 30);
      expect(info.totalEntries, 30);
    });

    test('detects broken streak when 2 days missed before today', () {
      final now = DateTime(2026, 11, 25);
      final entries = [
        _e('2026-11-21'),
        _e('2026-11-22'),
        _e('2026-11-25'),
      ];
      expect(StreakCalculator.currentStreak(entries, now: now), 1);
      expect(StreakCalculator.longestStreak(entries), 2);
    });
  });
}
