import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/models/mood_stats.dart';
import 'package:moodlog/utils/pattern_calculator.dart';

MoodEntry _e(String key, int mood) {
  final d = DateTime.parse(key);
  return MoodEntry(dateKey: key, mood: mood, createdAt: d, updatedAt: d);
}

void main() {
  final anchor = DateTime(2026, 11, 25);

  group('PatternCalculator trend delta thresholds', () {
    test('requires delta > 0.15 for improving and < -0.15 for declining', () {
      // Previous 7d (Nov 12..18) avg = 3.0; current 7d (Nov 19..25) avg = 3.2 -> +0.20 (improving)
      final up = [
        _e('2026-11-12', 3),
        _e('2026-11-19', 3),
        _e('2026-11-20', 3),
        _e('2026-11-21', 3),
        _e('2026-11-22', 3),
        _e('2026-11-23', 4),
      ];
      expect(
        PatternCalculator.summarizeTrends(up, now: anchor).direction,
        TrendDirection.improving,
      );

      // Previous 7d avg = 4.0; current 7d avg = 3.8 -> -0.20 (declining)
      final down = [
        _e('2026-11-12', 4),
        _e('2026-11-19', 4),
        _e('2026-11-20', 4),
        _e('2026-11-21', 4),
        _e('2026-11-22', 4),
        _e('2026-11-23', 3),
      ];
      expect(
        PatternCalculator.summarizeTrends(down, now: anchor).direction,
        TrendDirection.declining,
      );
    });
  });
}
