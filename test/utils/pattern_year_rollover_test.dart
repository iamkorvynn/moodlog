import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/models/mood_stats.dart';
import 'package:moodlog/utils/pattern_calculator.dart';

MoodEntry _e(String key, int mood) {
  final d = DateTime.parse(key);
  return MoodEntry(dateKey: key, mood: mood, createdAt: d, updatedAt: d);
}

void main() {
  group('PatternCalculator year-rollover window tests', () {
    test('computes 7-day average across Dec 29 to Jan 4 year rollover', () {
      final anchor = DateTime(2027, 1, 4);
      final entries = [
        _e('2026-12-28', 1), // outside 7d window
        _e('2026-12-29', 3),
        _e('2026-12-31', 4),
        _e('2027-01-01', 5),
        _e('2027-01-04', 4),
      ];
      expect(PatternCalculator.windowAverage(entries, 7, now: anchor), 4.0);
      expect(PatternCalculator.entriesInWindow(entries, 7, now: anchor), 4);
    });

    test('computes previous 7-day window across year rollover', () {
      final anchor = DateTime(2027, 1, 4);
      final entries = [
        _e('2026-12-22', 2),
        _e('2026-12-27', 4),
        _e('2027-01-03', 5),
      ];
      expect(
        PatternCalculator.previousWindowAverage(entries, 7, now: anchor),
        3.0,
      );
      expect(
        PatternCalculator.summarizeTrends(entries, now: anchor).direction,
        TrendDirection.improving,
      );
    });
  });
}
