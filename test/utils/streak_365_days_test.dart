import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/utils/date_utils.dart';
import 'package:moodlog/utils/streak_calculator.dart';

void main() {
  group('StreakCalculator long 365-day year streak', () {
    test('computes full 365-day continuous streak without off-by-one drift', () {
      final anchor = DateTime(2026, 11, 25);
      final entries = List.generate(365, (i) {
        final d = MoodDateUtils.addDays(anchor, -i);
        return MoodEntry(
          dateKey: MoodDateUtils.formatDateKey(d),
          mood: (i % 5) + 1,
          createdAt: d,
          updatedAt: d,
        );
      });

      final info = StreakCalculator.summarize(entries, now: anchor);
      expect(info.currentStreak, 365);
      expect(info.longestStreak, 365);
      expect(info.totalEntries, 365);
      expect(info.checkedInToday, isTrue);
    });

    test('handles reverse-sorted 100-day history with 2-day middle break', () {
      final anchor = DateTime(2026, 11, 25);
      final entries = <MoodEntry>[];
      for (var i = 0; i < 100; i++) {
        if (i == 40 || i == 41) continue;
        final d = MoodDateUtils.addDays(anchor, -i);
        entries.add(
          MoodEntry(
            dateKey: MoodDateUtils.formatDateKey(d),
            mood: 4,
            createdAt: d,
            updatedAt: d,
          ),
        );
      }

      final info = StreakCalculator.summarize(entries, now: anchor);
      expect(info.currentStreak, 40);
      expect(info.longestStreak, 58);
    });
  });
}
