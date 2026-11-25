import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/utils/stats_calculator.dart';

MoodEntry _e(String key, int mood, [List<String> tags = const []]) {
  final d = DateTime.parse(key);
  return MoodEntry(
    dateKey: key,
    mood: mood,
    tags: tags,
    createdAt: d,
    updatedAt: d,
  );
}

void main() {
  group('StatsCalculator multi-month scenarios', () {
    test('tracks 60-day history with mixed streaks and tag correlations', () {
      final anchor = DateTime(2026, 11, 25);
      final entries = <MoodEntry>[];
      for (var i = 0; i < 60; i++) {
        if (i == 20) continue; // break streak once 20 days ago
        final d = anchor.subtract(Duration(days: i));
        final key =
            '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
        final exercised = i.isEven;
        entries.add(
          _e(
            key,
            exercised ? 5 : 3,
            exercised ? ['Exercise', 'Health'] : ['Work'],
          ),
        );
      }

      final streaks = StatsCalculator.streaks(entries, now: anchor);
      final trends = StatsCalculator.trends(entries, now: anchor);
      final corrs = StatsCalculator.tagCorrelations(entries);

      expect(streaks.currentStreak, 20);
      expect(streaks.longestStreak, 39);
      expect(streaks.totalEntries, 59);
      expect(trends.entriesLast7Days, 7);
      expect(trends.entriesLast30Days, 29);

      final exercise = corrs.firstWhere((c) => c.tag == 'Exercise');
      final work = corrs.firstWhere((c) => c.tag == 'Work');
      expect(exercise.delta, 2.0);
      expect(work.delta, -2.0);
    });

    test('computes monthlySummary across consecutive months', () {
      final entries = [
        _e('2026-09-10', 2),
        _e('2026-10-01', 3),
        _e('2026-10-15', 5),
        _e('2026-11-25', 4),
      ];
      final sep = StatsCalculator.monthlySummary(entries, year: 2026, month: 9);
      final oct = StatsCalculator.monthlySummary(entries, year: 2026, month: 10);
      final nov = StatsCalculator.monthlySummary(entries, year: 2026, month: 11);

      expect(sep.averageMood, 2.0);
      expect(oct.entryCount, 2);
      expect(oct.averageMood, 4.0);
      expect(nov.bestMood, 4);
    });
  });
}
