import '../models/mood_entry.dart';
import '../models/mood_stats.dart';
import 'date_utils.dart';

/// Computes rolling mood averages, daily series, and weekday patterns.
class PatternCalculator {
  PatternCalculator._();

  /// Computes average mood across entries falling inside the trailing [days] inclusive of [now].
  static double? windowAverage(
    List<MoodEntry> entries,
    int days, {
    DateTime? now,
  }) {
    if (days <= 0 || entries.isEmpty) return null;
    final end = MoodDateUtils.dateOnly(now ?? DateTime.now());
    final start = MoodDateUtils.addDays(end, -(days - 1));
    final matching = _entriesInRange(entries, start, end);
    if (matching.isEmpty) return null;
    final sum = matching.fold<int>(0, (acc, e) => acc + e.mood);
    return sum / matching.length;
  }

  /// Computes average mood for the [days]-day window immediately preceding the current window.
  static double? previousWindowAverage(
    List<MoodEntry> entries,
    int days, {
    DateTime? now,
  }) {
    if (days <= 0 || entries.isEmpty) return null;
    final currentStart = MoodDateUtils.addDays(
      MoodDateUtils.dateOnly(now ?? DateTime.now()),
      -(days - 1),
    );
    final prevEnd = MoodDateUtils.addDays(currentStart, -1);
    final prevStart = MoodDateUtils.addDays(prevEnd, -(days - 1));
    final matching = _entriesInRange(entries, prevStart, prevEnd);
    if (matching.isEmpty) return null;
    final sum = matching.fold<int>(0, (acc, e) => acc + e.mood);
    return sum / matching.length;
  }

  /// Counts entries falling inside the trailing [days] inclusive of [now].
  static int entriesInWindow(
    List<MoodEntry> entries,
    int days, {
    DateTime? now,
  }) {
    if (days <= 0 || entries.isEmpty) return 0;
    final end = MoodDateUtils.dateOnly(now ?? DateTime.now());
    final start = MoodDateUtils.addDays(end, -(days - 1));
    return _entriesInRange(entries, start, end).length;
  }

  /// Produces an ordered daily series for the trailing [days] ending on [now].
  static List<DailyMoodPoint> moodSeries(
    List<MoodEntry> entries,
    int days, {
    DateTime? now,
  }) {
    if (days <= 0) return const [];
    final byKey = {for (final entry in entries) entry.dateKey: entry.mood};
    final keys = MoodDateUtils.trailingDateKeys(days, anchor: now);
    return keys
        .map(
          (key) => DailyMoodPoint(
            dateKey: key,
            date: MoodDateUtils.parseDateKey(key),
            mood: byKey[key],
          ),
        )
        .toList(growable: false);
  }

  /// Computes average mood per ISO weekday (1 = Monday .. 7 = Sunday) for days that have entries.
  static List<WeekdayAverage> weekdayAverages(List<MoodEntry> entries) {
    if (entries.isEmpty) return const [];
    final buckets = <int, List<int>>{};
    for (final entry in entries) {
      final weekday = entry.date.weekday;
      buckets.putIfAbsent(weekday, () => []).add(entry.mood);
    }

    final result = <WeekdayAverage>[];
    for (var weekday = 1; weekday <= 7; weekday++) {
      final scores = buckets[weekday];
      if (scores == null || scores.isEmpty) continue;
      final avg = scores.reduce((a, b) => a + b) / scores.length;
      result.add(
        WeekdayAverage(weekday: weekday, average: avg, count: scores.length),
      );
    }
    return result;
  }

  /// Summarizes 7-day, 30-day, trend direction, and best/worst weekday.
  static TrendStats summarizeTrends(
    List<MoodEntry> entries, {
    DateTime? now,
  }) {
    final avg7 = windowAverage(entries, 7, now: now);
    final avg30 = windowAverage(entries, 30, now: now);
    final prev7 = previousWindowAverage(entries, 7, now: now);
    final count7 = entriesInWindow(entries, 7, now: now);
    final count30 = entriesInWindow(entries, 30, now: now);

    double? delta7;
    TrendDirection direction;
    if (avg7 != null && prev7 != null) {
      delta7 = avg7 - prev7;
      if (delta7 > 0.15) {
        direction = TrendDirection.improving;
      } else if (delta7 < -0.15) {
        direction = TrendDirection.declining;
      } else {
        direction = TrendDirection.steady;
      }
    } else if (count7 >= 2) {
      direction = _intraWindowDirection(entries, 7, now: now);
    } else {
      direction = TrendDirection.insufficientData;
    }

    final weekdays = weekdayAverages(entries);
    WeekdayAverage? best;
    WeekdayAverage? worst;
    if (weekdays.isNotEmpty) {
      best = weekdays.reduce(
        (a, b) => a.average >= b.average ? a : b,
      );
      worst = weekdays.reduce(
        (a, b) => a.average <= b.average ? a : b,
      );
    }

    return TrendStats(
      average7Days: avg7,
      average30Days: avg30,
      previous7DaysAverage: prev7,
      delta7Days: delta7,
      direction: direction,
      bestWeekday: best,
      worstWeekday: worst,
      entriesLast7Days: count7,
      entriesLast30Days: count30,
    );
  }

  /// Summarizes entries falling within the given calendar [year] and [month].
  static MonthlySummary monthlySummary(
    List<MoodEntry> entries, {
    required int year,
    required int month,
  }) {
    final matching = entries
        .where((e) => e.date.year == year && e.date.month == month)
        .toList();
    if (matching.isEmpty) {
      return MonthlySummary(year: year, month: month, entryCount: 0);
    }
    var sum = 0;
    var best = matching.first.mood;
    var worst = matching.first.mood;
    for (final entry in matching) {
      sum += entry.mood;
      if (entry.mood > best) best = entry.mood;
      if (entry.mood < worst) worst = entry.mood;
    }
    return MonthlySummary(
      year: year,
      month: month,
      entryCount: matching.length,
      averageMood: sum / matching.length,
      bestMood: best,
      worstMood: worst,
    );
  }

  static TrendDirection _intraWindowDirection(
    List<MoodEntry> entries,
    int days, {
    DateTime? now,
  }) {
    final end = MoodDateUtils.dateOnly(now ?? DateTime.now());
    final start = MoodDateUtils.addDays(end, -(days - 1));
    final recent = _entriesInRange(entries, start, end)
      ..sort((a, b) => a.dateKey.compareTo(b.dateKey));
    if (recent.length < 2) return TrendDirection.insufficientData;
    final mid = recent.length ~/ 2;
    final firstHalf = recent.sublist(0, mid);
    final secondHalf = recent.sublist(mid);
    final firstAvg =
        firstHalf.fold<int>(0, (s, e) => s + e.mood) / firstHalf.length;
    final secondAvg =
        secondHalf.fold<int>(0, (s, e) => s + e.mood) / secondHalf.length;
    final diff = secondAvg - firstAvg;
    if (diff > 0.15) return TrendDirection.improving;
    if (diff < -0.15) return TrendDirection.declining;
    return TrendDirection.steady;
  }

  static List<MoodEntry> _entriesInRange(
    List<MoodEntry> entries,
    DateTime start,
    DateTime end,
  ) {
    final startKey = MoodDateUtils.formatDateKey(start);
    final endKey = MoodDateUtils.formatDateKey(end);
    return entries
        .where(
          (e) =>
              e.dateKey.compareTo(startKey) >= 0 &&
              e.dateKey.compareTo(endKey) <= 0,
        )
        .toList();
  }
}
