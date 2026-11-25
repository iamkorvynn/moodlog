import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_stats.dart';

void main() {
  group('MoodStats edge cases', () {
    test('TagCorrelation treats delta within [-0.05, 0.05] as neutral', () {
      const upperBoundary = TagCorrelation(
        tag: 'A',
        withTagAverage: 3.05,
        withoutTagAverage: 3.00,
        delta: 0.05,
        withTagCount: 2,
        withoutTagCount: 2,
      );
      const lowerBoundary = TagCorrelation(
        tag: 'B',
        withTagAverage: 2.95,
        withoutTagAverage: 3.00,
        delta: -0.05,
        withTagCount: 2,
        withoutTagCount: 2,
      );
      expect(upperBoundary.isPositive, isFalse);
      expect(upperBoundary.isNegative, isFalse);
      expect(lowerBoundary.isPositive, isFalse);
      expect(lowerBoundary.isNegative, isFalse);
    });

    test('MonthlySummary stores null averages when entryCount is 0', () {
      const empty = MonthlySummary(year: 2026, month: 11, entryCount: 0);
      expect(empty.averageMood, isNull);
      expect(empty.bestMood, isNull);
      expect(empty.worstMood, isNull);
    });

    test('MonthlySummary holds computed values when entries exist', () {
      const filled = MonthlySummary(
        year: 2026,
        month: 11,
        entryCount: 5,
        averageMood: 4.2,
        bestMood: 5,
        worstMood: 3,
      );
      expect(filled.entryCount, 5);
      expect(filled.averageMood, 4.2);
      expect(filled.bestMood, 5);
      expect(filled.worstMood, 3);
    });

    test('WeekdayAverage and TagFrequency expose exact fields', () {
      const wd = WeekdayAverage(weekday: 6, average: 4.75, count: 4);
      const tf = TagFrequency(tag: 'Sleep', count: 8, percentage: 80.0);
      expect(wd.weekday, 6);
      expect(wd.average, 4.75);
      expect(wd.count, 4);
      expect(tf.tag, 'Sleep');
      expect(tf.count, 8);
      expect(tf.percentage, 80.0);
    });
  });
}
