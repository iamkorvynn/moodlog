import '../models/mood_entry.dart';
import '../models/mood_stats.dart';
import 'date_utils.dart';

/// Computes current and longest daily check-in streaks.
class StreakCalculator {
  StreakCalculator._();

  /// Computes the active consecutive-day streak ending today (or yesterday if today is not yet logged).
  static int currentStreak(List<MoodEntry> entries, {DateTime? now}) {
    if (entries.isEmpty) return 0;
    final keys = entries.map((e) => e.dateKey).toSet();
    final today = MoodDateUtils.dateOnly(now ?? DateTime.now());
    final todayKey = MoodDateUtils.formatDateKey(today);
    final yesterday = MoodDateUtils.addDays(today, -1);
    final yesterdayKey = MoodDateUtils.formatDateKey(yesterday);

    DateTime cursor;
    if (keys.contains(todayKey)) {
      cursor = today;
    } else if (keys.contains(yesterdayKey)) {
      cursor = yesterday;
    } else {
      return 0;
    }

    var streak = 0;
    while (keys.contains(MoodDateUtils.formatDateKey(cursor))) {
      streak++;
      cursor = MoodDateUtils.addDays(cursor, -1);
    }
    return streak;
  }

  /// Computes the longest historical run of consecutive daily check-ins.
  static int longestStreak(List<MoodEntry> entries) {
    if (entries.isEmpty) return 0;
    final uniqueDays =
        entries.map((e) => e.date).toSet().toList()
          ..sort((a, b) => a.compareTo(b));

    var longest = 1;
    var run = 1;
    for (var i = 1; i < uniqueDays.length; i++) {
      final gap = MoodDateUtils.daysBetween(uniqueDays[i - 1], uniqueDays[i]);
      if (gap == 1) {
        run++;
        if (run > longest) longest = run;
      } else if (gap > 1) {
        run = 1;
      }
    }
    return longest;
  }

  /// Returns complete [StreakInfo] for [entries].
  static StreakInfo summarize(List<MoodEntry> entries, {DateTime? now}) {
    if (entries.isEmpty) return StreakInfo.empty;
    final todayKey = MoodDateUtils.formatDateKey(
      MoodDateUtils.dateOnly(now ?? DateTime.now()),
    );
    final checkedInToday = entries.any((e) => e.dateKey == todayKey);
    return StreakInfo(
      currentStreak: currentStreak(entries, now: now),
      longestStreak: longestStreak(entries),
      totalEntries: entries.length,
      checkedInToday: checkedInToday,
    );
  }
}
