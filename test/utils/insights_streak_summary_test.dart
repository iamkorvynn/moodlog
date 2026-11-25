import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_stats.dart';
import 'package:moodlog/utils/mood_insights_helper.dart';

void main() {
  group('MoodInsightsHelper.summarizeStreak', () {
    test('prompts first check-in when totalEntries is 0', () {
      expect(
        MoodInsightsHelper.summarizeStreak(StreakInfo.empty),
        'Start your first daily check-in today.',
      );
    });

    test('encourages restarting streak when currentStreak is 0 with past history', () {
      const info = StreakInfo(
        currentStreak: 0,
        longestStreak: 5,
        totalEntries: 7,
        checkedInToday: false,
      );
      expect(
        MoodInsightsHelper.summarizeStreak(info),
        contains('best: 5d'),
      );
    });

    test('reminds to check in today when streak is active from yesterday', () {
      const info = StreakInfo(
        currentStreak: 4,
        longestStreak: 4,
        totalEntries: 4,
        checkedInToday: false,
      );
      expect(
        MoodInsightsHelper.summarizeStreak(info),
        '4-day streak active — check in today to keep it going!',
      );
    });

    test('celebrates streak when checked in today', () {
      const info = StreakInfo(
        currentStreak: 6,
        longestStreak: 10,
        totalEntries: 20,
        checkedInToday: true,
      );
      expect(
        MoodInsightsHelper.summarizeStreak(info),
        '6-day streak kept alive today!',
      );
    });
  });
}
