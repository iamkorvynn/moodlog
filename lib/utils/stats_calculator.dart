import '../models/mood_entry.dart';
import '../models/mood_stats.dart';
import 'correlation_calculator.dart';
import 'pattern_calculator.dart';
import 'streak_calculator.dart';

/// Unified analytics facade delegating to streak, pattern, and correlation calculators.
class StatsCalculator {
  StatsCalculator._();

  static StreakInfo streaks(List<MoodEntry> entries, {DateTime? now}) =>
      StreakCalculator.summarize(entries, now: now);

  static TrendStats trends(List<MoodEntry> entries, {DateTime? now}) =>
      PatternCalculator.summarizeTrends(entries, now: now);

  static List<DailyMoodPoint> series(
    List<MoodEntry> entries,
    int days, {
    DateTime? now,
  }) => PatternCalculator.moodSeries(entries, days, now: now);

  static List<WeekdayAverage> weekdays(List<MoodEntry> entries) =>
      PatternCalculator.weekdayAverages(entries);

  static List<TagFrequency> tagFrequencies(List<MoodEntry> entries) =>
      CorrelationCalculator.tagFrequencies(entries);

  static List<TagCorrelation> tagCorrelations(List<MoodEntry> entries) =>
      CorrelationCalculator.tagCorrelations(entries);

  static MonthlySummary monthlySummary(
    List<MoodEntry> entries, {
    required int year,
    required int month,
  }) => PatternCalculator.monthlySummary(entries, year: year, month: month);
}
