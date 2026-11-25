import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/utils/date_utils.dart';
import 'package:moodlog/utils/pattern_calculator.dart';

MoodEntry _entryFor(DateTime dt, int mood) {
  return MoodEntry(
    dateKey: MoodDateUtils.formatDateKey(dt),
    mood: mood,
    createdAt: dt,
    updatedAt: dt,
  );
}

void main() {
  final anchor = DateTime(2026, 11, 25);

  group('PatternCalculator matrix tests', () {
    for (var score = 1; score <= 5; score++) {
      test('uniform 7-day entries at mood $score yield $score.0 average', () {
        final entries = List.generate(
          7,
          (i) => _entryFor(MoodDateUtils.addDays(anchor, -i), score),
        );
        expect(PatternCalculator.windowAverage(entries, 7, now: anchor), score.toDouble());
        expect(PatternCalculator.entriesInWindow(entries, 7, now: anchor), 7);
      });
    }

    for (final days in [1, 7, 14, 30]) {
      test('moodSeries returns exact length $days with correct anchor', () {
        final series = PatternCalculator.moodSeries(
          [_entryFor(anchor, 4)],
          days,
          now: anchor,
        );
        expect(series.length, days);
        expect(series.last.mood, 4);
      });
    }
  });
}
