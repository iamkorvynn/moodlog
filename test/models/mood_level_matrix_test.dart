import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/mood_level.dart';

void main() {
  group('MoodLevel comprehensive matrix', () {
    for (final level in MoodLevel.values) {
      test('level ${level.score} (${level.defaultLabel}) has valid metadata', () {
        expect(MoodLevel.fromScore(level.score), level);
        expect(level.defaultLabel.isNotEmpty, isTrue);
        expect(level.description.isNotEmpty, isTrue);
        expect(level.colorFor(Brightness.light), level.color);
        expect(level.colorFor(Brightness.dark), level.darkColor);
        expect(level.labelWith(null), level.defaultLabel);
        expect(level.labelWith({level.score: 'Custom ${level.score}'}), 'Custom ${level.score}');
      });
    }

    for (final sample in [
      (avg: 1.0, expected: MoodLevel.awful),
      (avg: 1.2, expected: MoodLevel.awful),
      (avg: 1.8, expected: MoodLevel.low),
      (avg: 2.2, expected: MoodLevel.low),
      (avg: 2.7, expected: MoodLevel.okay),
      (avg: 3.3, expected: MoodLevel.okay),
      (avg: 3.8, expected: MoodLevel.good),
      (avg: 4.3, expected: MoodLevel.good),
      (avg: 4.6, expected: MoodLevel.great),
      (avg: 5.0, expected: MoodLevel.great),
    ]) {
      test('fromAverage(${sample.avg}) resolves to ${sample.expected.name}', () {
        expect(MoodLevel.fromAverage(sample.avg), sample.expected);
      });
    }
  });
}
