import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/mood_level.dart';

void main() {
  group('MoodLevel', () {
    test('has exactly 5 ordered levels from 1 to 5', () {
      expect(MoodLevel.values.length, 5);
      expect(MoodLevel.values.map((m) => m.score).toList(), [1, 2, 3, 4, 5]);
    });

    test('default labels match Awful, Low, Okay, Good, Great', () {
      expect(MoodLevel.defaultLabels, {
        1: 'Awful',
        2: 'Low',
        3: 'Okay',
        4: 'Good',
        5: 'Great',
      });
    });

    test('each level has distinct light color, dark color, and icon', () {
      final lightColors = MoodLevel.values.map((m) => m.color).toSet();
      final darkColors = MoodLevel.values.map((m) => m.darkColor).toSet();
      final icons = MoodLevel.values.map((m) => m.icon).toSet();
      expect(lightColors.length, 5);
      expect(darkColors.length, 5);
      expect(icons.length, 5);
    });

    test('fromScore resolves valid scores and clamps out-of-range scores', () {
      expect(MoodLevel.fromScore(1), MoodLevel.awful);
      expect(MoodLevel.fromScore(3), MoodLevel.okay);
      expect(MoodLevel.fromScore(5), MoodLevel.great);
      expect(MoodLevel.fromScore(0), MoodLevel.awful);
      expect(MoodLevel.fromScore(-4), MoodLevel.awful);
      expect(MoodLevel.fromScore(99), MoodLevel.great);
    });

    test('fromAverage rounds to nearest mood level', () {
      expect(MoodLevel.fromAverage(1.4), MoodLevel.awful);
      expect(MoodLevel.fromAverage(2.6), MoodLevel.okay);
      expect(MoodLevel.fromAverage(4.5), MoodLevel.great);
    });

    test('colorFor adapts to light and dark brightness', () {
      expect(MoodLevel.good.colorFor(Brightness.light), MoodLevel.good.color);
      expect(
        MoodLevel.good.colorFor(Brightness.dark),
        MoodLevel.good.darkColor,
      );
    });

    test('labelWith uses custom non-empty label and falls back on blank', () {
      final custom = {1: 'Rough', 5: '  ', 4: ' Happy '};
      expect(MoodLevel.awful.labelWith(custom), 'Rough');
      expect(MoodLevel.great.labelWith(custom), 'Great');
      expect(MoodLevel.good.labelWith(custom), 'Happy');
      expect(MoodLevel.okay.labelWith(null), 'Okay');
    });
  });
}
