import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/models/mood_stats.dart';
import 'package:moodlog/utils/pattern_calculator.dart';

MoodEntry _e(String key, int mood) {
  final d = DateTime.parse(key);
  return MoodEntry(dateKey: key, mood: mood, createdAt: d, updatedAt: d);
}

void main() {
  final anchor = DateTime(2026, 11, 25, 20, 0);

  group('PatternCalculator edge cases', () {
    test('windowAverage returns null for non-positive days', () {
      final entries = [_e('2026-11-25', 4)];
      expect(PatternCalculator.windowAverage(entries, 0, now: anchor), isNull);
      expect(PatternCalculator.windowAverage(entries, -3, now: anchor), isNull);
      expect(
        PatternCalculator.previousWindowAverage(entries, 0, now: anchor),
        isNull,
      );
      expect(PatternCalculator.entriesInWindow(entries, 0, now: anchor), 0);
    });

    test('windowAverage respects exact 30-day inclusive window boundaries', () {
      // 30-day window ending 2026-11-25 starts on 2026-10-27.
      final entries = [
        _e('2026-10-26', 1), // excluded
        _e('2026-10-27', 3), // included
        _e('2026-11-25', 5), // included
      ];
      expect(PatternCalculator.windowAverage(entries, 30, now: anchor), 4.0);
      expect(PatternCalculator.entriesInWindow(entries, 30, now: anchor), 2);
    });

    test('moodSeries supports 30-day horizon and empty days parameter', () {
      expect(PatternCalculator.moodSeries(const [], 0, now: anchor), isEmpty);
      final series30 = PatternCalculator.moodSeries(
        [_e('2026-10-27', 2), _e('2026-11-25', 5)],
        30,
        now: anchor,
      );
      expect(series30.length, 30);
      expect(series30.first.mood, 2);
      expect(series30.last.mood, 5);
      expect(series30.where((p) => p.hasEntry).length, 2);
    });

    test('weekdayAverages covers all 7 weekdays in Monday..Sunday order', () {
      final entries = [
        _e('2026-11-29', 5), // Sun (7)
        _e('2026-11-23', 2), // Mon (1)
        _e('2026-11-25', 4), // Wed (3)
        _e('2026-11-27', 3), // Fri (5)
      ];
      final list = PatternCalculator.weekdayAverages(entries);
      expect(list.map((w) => w.weekday).toList(), [1, 3, 5, 7]);
      expect(list.last.average, 5.0);
    });

    test('summarizeTrends treats delta within 0.15 as steady', () {
      final entries = [
        _e('2026-11-15', 3),
        _e('2026-11-16', 4), // prev7 avg = 3.5
        _e('2026-11-24', 3),
        _e('2026-11-25', 4), // cur7 avg = 3.5, delta = 0
      ];
      final stats = PatternCalculator.summarizeTrends(entries, now: anchor);
      expect(stats.direction, TrendDirection.steady);
      expect(stats.delta7Days, 0.0);
    });

    test('monthlySummary computes count, average, best, and worst mood for month', () {
      final entries = [
        _e('2026-10-31', 1),
        _e('2026-11-05', 2),
        _e('2026-11-15', 5),
        _e('2026-11-25', 5),
      ];
      final nov = PatternCalculator.monthlySummary(
        entries,
        year: 2026,
        month: 11,
      );
      final dec = PatternCalculator.monthlySummary(
        entries,
        year: 2026,
        month: 12,
      );
      expect(nov.entryCount, 3);
      expect(nov.averageMood, 4.0);
      expect(nov.bestMood, 5);
      expect(nov.worstMood, 2);
      expect(dec.entryCount, 0);
      expect(dec.averageMood, isNull);
    });
  });
}
