import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_stats.dart';

void main() {
  group('MoodStats models', () {
    test('StreakInfo.empty initializes zeroes and false', () {
      expect(StreakInfo.empty.currentStreak, 0);
      expect(StreakInfo.empty.longestStreak, 0);
      expect(StreakInfo.empty.totalEntries, 0);
      expect(StreakInfo.empty.checkedInToday, isFalse);
    });

    test('TagCorrelation flags positive and negative deltas outside 0.05', () {
      const positive = TagCorrelation(
        tag: 'Exercise',
        withTagAverage: 4.5,
        withoutTagAverage: 3.5,
        delta: 1.0,
        withTagCount: 4,
        withoutTagCount: 6,
      );
      const neutral = TagCorrelation(
        tag: 'Work',
        withTagAverage: 3.52,
        withoutTagAverage: 3.50,
        delta: 0.02,
        withTagCount: 5,
        withoutTagCount: 5,
      );
      const negative = TagCorrelation(
        tag: 'Late Night',
        withTagAverage: 2.1,
        withoutTagAverage: 3.8,
        delta: -1.7,
        withTagCount: 3,
        withoutTagCount: 7,
      );

      expect(positive.isPositive, isTrue);
      expect(positive.isNegative, isFalse);
      expect(neutral.isPositive, isFalse);
      expect(neutral.isNegative, isFalse);
      expect(negative.isNegative, isTrue);
    });

    test('DailyMoodPoint reports whether an entry exists', () {
      final empty = DailyMoodPoint(
        dateKey: '2026-11-24',
        date: DateTime(2026, 11, 24),
      );
      final logged = DailyMoodPoint(
        dateKey: '2026-11-25',
        date: DateTime(2026, 11, 25),
        mood: 4,
      );
      expect(empty.hasEntry, isFalse);
      expect(logged.hasEntry, isTrue);
    });
  });
}
