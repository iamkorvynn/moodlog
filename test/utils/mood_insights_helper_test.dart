import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_stats.dart';
import 'package:moodlog/utils/mood_insights_helper.dart';

void main() {
  group('MoodInsightsHelper', () {
    test('prompts to log a day when average7Days is null', () {
      const stats = TrendStats(
        direction: TrendDirection.insufficientData,
        entriesLast7Days: 0,
        entriesLast30Days: 0,
      );
      expect(
        MoodInsightsHelper.summarizeWeek(stats),
        contains('Log at least one day this week'),
      );
    });

    test('formats improving summary with best weekday', () {
      const stats = TrendStats(
        average7Days: 4.3,
        direction: TrendDirection.improving,
        bestWeekday: WeekdayAverage(weekday: 6, average: 4.8, count: 2),
        entriesLast7Days: 5,
        entriesLast30Days: 10,
      );
      final text = MoodInsightsHelper.summarizeWeek(stats);
      expect(text, contains('4.3/5'));
      expect(text, contains('trending upward'));
      expect(text, contains('Saturday'));
    });

    test('formats steady summary', () {
      const stats = TrendStats(
        average7Days: 3.5,
        direction: TrendDirection.steady,
        entriesLast7Days: 4,
        entriesLast30Days: 8,
      );
      expect(MoodInsightsHelper.summarizeWeek(stats), contains('holding steady'));
    });

    test('formats declining summary', () {
      const stats = TrendStats(
        average7Days: 2.4,
        direction: TrendDirection.declining,
        entriesLast7Days: 3,
        entriesLast30Days: 6,
      );
      expect(
        MoodInsightsHelper.summarizeWeek(stats),
        contains('trending slightly lower'),
      );
    });

    test('formats baseline summary when insufficientData has 1 entry this week', () {
      const stats = TrendStats(
        average7Days: 4.0,
        direction: TrendDirection.insufficientData,
        entriesLast7Days: 1,
        entriesLast30Days: 1,
      );
      expect(
        MoodInsightsHelper.summarizeWeek(stats),
        contains('building your baseline'),
      );
    });
  });
}
