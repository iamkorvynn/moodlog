import '../models/mood_stats.dart';
import 'date_utils.dart';

/// Generates concise, plain-English summaries from mood analytics.
class MoodInsightsHelper {
  MoodInsightsHelper._();

  /// Produces a friendly one-sentence summary of weekly patterns.
  static String summarizeWeek(TrendStats stats) {
    final avg = stats.average7Days;
    if (avg == null) {
      return 'Log at least one day this week to see your weekly mood summary.';
    }

    final avgText = avg.toStringAsFixed(1);
    final trendPhrase = switch (stats.direction) {
      TrendDirection.improving => 'trending upward',
      TrendDirection.steady => 'holding steady',
      TrendDirection.declining => 'trending slightly lower',
      TrendDirection.insufficientData => 'building your baseline',
    };

    final best = stats.bestWeekday;
    if (best != null) {
      final dayName = MoodDateUtils.weekdayFullLabel(best.weekday);
      return 'Your 7-day average is $avgText/5 and $trendPhrase. Best weekday so far: $dayName.';
    }
    return 'Your 7-day average is $avgText/5 and $trendPhrase.';
  }

  /// Produces a short encouraging streak subtitle for the Dashboard.
  static String summarizeStreak(StreakInfo streak) {
    if (streak.totalEntries == 0) {
      return 'Start your first daily check-in today.';
    }
    if (streak.currentStreak == 0) {
      return 'Log today to start a fresh streak (best: ${streak.longestStreak}d).';
    }
    if (!streak.checkedInToday) {
      return '${streak.currentStreak}-day streak active — check in today to keep it going!';
    }
    return '${streak.currentStreak}-day streak kept alive today!';
  }
}
