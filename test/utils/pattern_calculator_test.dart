import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/models/mood_stats.dart';
import 'package:moodlog/utils/pattern_calculator.dart';

MoodEntry _entry(String dateKey, int mood) {
  final dt = DateTime.parse(dateKey);
  return MoodEntry(
    dateKey: dateKey,
    mood: mood,
    createdAt: dt,
    updatedAt: dt,
  );
}

void main() {
  final anchor = DateTime(2026, 11, 25, 18, 0);

  group('PatternCalculator', () {
    test('windowAverage returns null when no entries fall in window', () {
      expect(PatternCalculator.windowAverage(const [], 7, now: anchor), isNull);
      final old = [_entry('2026-10-01', 5)];
      expect(PatternCalculator.windowAverage(old, 7, now: anchor), isNull);
    });

    test('windowAverage includes today and trailing N-1 days', () {
      final entries = [
        _entry('2026-11-18', 1), // outside 7-day window (Nov 19..Nov 25)
        _entry('2026-11-19', 3),
        _entry('2026-11-25', 5),
      ];
      expect(PatternCalculator.windowAverage(entries, 7, now: anchor), 4.0);
      expect(PatternCalculator.entriesInWindow(entries, 7, now: anchor), 2);
    });

    test('previousWindowAverage computes preceding 7-day block', () {
      final entries = [
        _entry('2026-11-12', 2), // in Nov 12..Nov 18
        _entry('2026-11-18', 4), // in Nov 12..Nov 18
        _entry('2026-11-25', 5), // in Nov 19..Nov 25
      ];
      expect(
        PatternCalculator.previousWindowAverage(entries, 7, now: anchor),
        3.0,
      );
    });

    test('moodSeries returns exact length with null gaps for unlogged days', () {
      final entries = [_entry('2026-11-23', 4), _entry('2026-11-25', 5)];
      final series = PatternCalculator.moodSeries(entries, 4, now: anchor);
      expect(series.length, 4);
      expect(series[0].dateKey, '2026-11-22');
      expect(series[0].mood, isNull);
      expect(series[1].mood, 4);
      expect(series[2].mood, isNull);
      expect(series[3].mood, 5);
    });

    test('weekdayAverages groups scores by ISO weekday', () {
      // 2026-11-23 Mon, 2026-11-16 Mon, 2026-11-25 Wed
      final entries = [
        _entry('2026-11-16', 2),
        _entry('2026-11-23', 4),
        _entry('2026-11-25', 5),
      ];
      final weekdays = PatternCalculator.weekdayAverages(entries);
      expect(weekdays.length, 2);
      expect(weekdays.first.weekday, 1);
      expect(weekdays.first.average, 3.0);
      expect(weekdays.first.count, 2);
      expect(weekdays.last.weekday, 3);
      expect(weekdays.last.average, 5.0);
    });

    test('summarizeTrends detects improving, declining, and steady trends', () {
      final improving = [
        _entry('2026-11-13', 2),
        _entry('2026-11-15', 2),
        _entry('2026-11-23', 4),
        _entry('2026-11-25', 5),
      ];
      final declining = [
        _entry('2026-11-13', 5),
        _entry('2026-11-15', 4),
        _entry('2026-11-23', 2),
        _entry('2026-11-25', 2),
      ];
      final steady = [
        _entry('2026-11-15', 3),
        _entry('2026-11-25', 3),
      ];

      expect(
        PatternCalculator.summarizeTrends(improving, now: anchor).direction,
        TrendDirection.improving,
      );
      expect(
        PatternCalculator.summarizeTrends(declining, now: anchor).direction,
        TrendDirection.declining,
      );
      expect(
        PatternCalculator.summarizeTrends(steady, now: anchor).direction,
        TrendDirection.steady,
      );
    });

    test('summarizeTrends falls back to intra-window trend when previous window empty', () {
      final entries = [
        _entry('2026-11-20', 2),
        _entry('2026-11-24', 5),
      ];
      final summary = PatternCalculator.summarizeTrends(entries, now: anchor);
      expect(summary.direction, TrendDirection.improving);
      expect(summary.bestWeekday?.weekday, DateTime(2026, 11, 24).weekday);
      expect(summary.worstWeekday?.weekday, DateTime(2026, 11, 20).weekday);
    });

    test('summarizeTrends reports insufficientData with fewer than 2 entries', () {
      final summary = PatternCalculator.summarizeTrends(
        [_entry('2026-11-25', 4)],
        now: anchor,
      );
      expect(summary.direction, TrendDirection.insufficientData);
    });
  });
}
