import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/models/mood_stats.dart';
import 'package:moodlog/utils/stats_calculator.dart';

MoodEntry _entry(String dateKey, int mood, [List<String> tags = const []]) {
  final dt = DateTime.parse(dateKey);
  return MoodEntry(
    dateKey: dateKey,
    mood: mood,
    tags: tags,
    createdAt: dt,
    updatedAt: dt,
  );
}

void main() {
  group('StatsCalculator facade', () {
    test('delegates all analytics consistently for empty entries', () {
      final now = DateTime(2026, 11, 25);
      expect(StatsCalculator.streaks(const [], now: now).currentStreak, 0);
      expect(
        StatsCalculator.trends(const [], now: now).direction,
        TrendDirection.insufficientData,
      );
      expect(StatsCalculator.series(const [], 7, now: now).length, 7);
      expect(StatsCalculator.weekdays(const []), isEmpty);
      expect(StatsCalculator.tagFrequencies(const []), isEmpty);
      expect(StatsCalculator.tagCorrelations(const []), isEmpty);
    });

    test('aggregates streaks, trends, series, and tag metrics together', () {
      final now = DateTime(2026, 11, 25);
      final entries = [
        _entry('2026-11-23', 2, ['Work']),
        _entry('2026-11-24', 4, ['Exercise']),
        _entry('2026-11-25', 5, ['Exercise', 'Friends']),
      ];

      final streaks = StatsCalculator.streaks(entries, now: now);
      final trends = StatsCalculator.trends(entries, now: now);
      final series = StatsCalculator.series(entries, 7, now: now);
      final freqs = StatsCalculator.tagFrequencies(entries);
      final corrs = StatsCalculator.tagCorrelations(entries);

      expect(streaks.currentStreak, 3);
      expect(streaks.longestStreak, 3);
      expect(trends.average7Days, closeTo(11 / 3, 0.001));
      expect(series.where((p) => p.hasEntry).length, 3);
      expect(freqs.first.tag, 'Exercise');
      expect(corrs.first.tag, 'Exercise');
    });
  });
}
