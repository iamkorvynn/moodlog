/// Current and longest check-in streak summary.
class StreakInfo {
  const StreakInfo({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalEntries,
    required this.checkedInToday,
  });

  final int currentStreak;
  final int longestStreak;
  final int totalEntries;
  final bool checkedInToday;

  static const StreakInfo empty = StreakInfo(
    currentStreak: 0,
    longestStreak: 0,
    totalEntries: 0,
    checkedInToday: false,
  );
}

/// Average mood score for a specific ISO weekday (1 = Monday .. 7 = Sunday).
class WeekdayAverage {
  const WeekdayAverage({
    required this.weekday,
    required this.average,
    required this.count,
  });

  final int weekday;
  final double average;
  final int count;
}

/// Frequency summary for a tag across logged entries.
class TagFrequency {
  const TagFrequency({
    required this.tag,
    required this.count,
    required this.percentage,
  });

  final String tag;
  final int count;
  final double percentage;
}

/// Comparison of mood on days with vs without a tag.
class TagCorrelation {
  const TagCorrelation({
    required this.tag,
    required this.withTagAverage,
    required this.withoutTagAverage,
    required this.delta,
    required this.withTagCount,
    required this.withoutTagCount,
  });

  final String tag;
  final double withTagAverage;
  final double withoutTagAverage;
  final double delta;
  final int withTagCount;
  final int withoutTagCount;

  bool get isPositive => delta > 0.05;
  bool get isNegative => delta < -0.05;
}

/// Single day point used in mood trend charts.
class DailyMoodPoint {
  const DailyMoodPoint({
    required this.dateKey,
    required this.date,
    this.mood,
  });

  final String dateKey;
  final DateTime date;
  final int? mood;

  bool get hasEntry => mood != null;
}

/// Direction of the 7-day mood trend relative to the preceding 7 days.
enum TrendDirection { improving, steady, declining, insufficientData }

/// Aggregated weekly and 30-day mood pattern summary.
class TrendStats {
  const TrendStats({
    this.average7Days,
    this.average30Days,
    this.previous7DaysAverage,
    this.delta7Days,
    required this.direction,
    this.bestWeekday,
    this.worstWeekday,
    required this.entriesLast7Days,
    required this.entriesLast30Days,
  });

  final double? average7Days;
  final double? average30Days;
  final double? previous7DaysAverage;
  final double? delta7Days;
  final TrendDirection direction;
  final WeekdayAverage? bestWeekday;
  final WeekdayAverage? worstWeekday;
  final int entriesLast7Days;
  final int entriesLast30Days;
}

/// Summary of entries logged within a single calendar month.
class MonthlySummary {
  const MonthlySummary({
    required this.year,
    required this.month,
    required this.entryCount,
    this.averageMood,
    this.bestMood,
    this.worstMood,
  });

  final int year;
  final int month;
  final int entryCount;
  final double? averageMood;
  final int? bestMood;
  final int? worstMood;
}
