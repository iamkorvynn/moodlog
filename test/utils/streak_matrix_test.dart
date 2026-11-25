import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/utils/date_utils.dart';
import 'package:moodlog/utils/streak_calculator.dart';

MoodEntry _entryFor(DateTime dt, [int mood = 4]) {
  return MoodEntry(
    dateKey: MoodDateUtils.formatDateKey(dt),
    mood: mood,
    createdAt: dt,
    updatedAt: dt,
  );
}

void main() {
  final anchor = DateTime(2026, 11, 25);

  group('StreakCalculator matrix tests', () {
    for (var length = 1; length <= 14; length++) {
      test('computes $length-day streak ending today accurately', () {
        final entries = List.generate(
          length,
          (i) => _entryFor(MoodDateUtils.addDays(anchor, -i)),
        );
        final summary = StreakCalculator.summarize(entries, now: anchor);
        expect(summary.currentStreak, length);
        expect(summary.longestStreak, length);
        expect(summary.checkedInToday, isTrue);
      });

      test('computes $length-day active streak ending yesterday accurately', () {
        final entries = List.generate(
          length,
          (i) => _entryFor(MoodDateUtils.addDays(anchor, -(i + 1))),
        );
        final summary = StreakCalculator.summarize(entries, now: anchor);
        expect(summary.currentStreak, length);
        expect(summary.longestStreak, length);
        expect(summary.checkedInToday, isFalse);
      });
    }
  });
}
