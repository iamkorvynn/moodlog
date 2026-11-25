import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/mood_level.dart';

void main() {
  group('MoodLevel edge cases', () {
    test('scores map 1-to-1 with expected enum names', () {
      expect(MoodLevel.fromScore(1), MoodLevel.awful);
      expect(MoodLevel.fromScore(2), MoodLevel.low);
      expect(MoodLevel.fromScore(3), MoodLevel.okay);
      expect(MoodLevel.fromScore(4), MoodLevel.good);
      expect(MoodLevel.fromScore(5), MoodLevel.great);
    });

    test('fromScore clamps extreme negative and positive values', () {
      expect(MoodLevel.fromScore(-999), MoodLevel.awful);
      expect(MoodLevel.fromScore(0), MoodLevel.awful);
      expect(MoodLevel.fromScore(6), MoodLevel.great);
      expect(MoodLevel.fromScore(999), MoodLevel.great);
    });

    test('fromAverage handles rounding boundaries accurately', () {
      expect(MoodLevel.fromAverage(1.0), MoodLevel.awful);
      expect(MoodLevel.fromAverage(1.49), MoodLevel.awful);
      expect(MoodLevel.fromAverage(1.50), MoodLevel.low);
      expect(MoodLevel.fromAverage(2.49), MoodLevel.low);
      expect(MoodLevel.fromAverage(2.50), MoodLevel.okay);
      expect(MoodLevel.fromAverage(3.49), MoodLevel.okay);
      expect(MoodLevel.fromAverage(3.50), MoodLevel.good);
      expect(MoodLevel.fromAverage(4.49), MoodLevel.good);
      expect(MoodLevel.fromAverage(4.50), MoodLevel.great);
      expect(MoodLevel.fromAverage(5.0), MoodLevel.great);
    });

    test('descriptions are non-empty and unique across levels', () {
      final descriptions = MoodLevel.values.map((m) => m.description).toSet();
      expect(descriptions.length, 5);
      expect(descriptions.every((d) => d.trim().isNotEmpty), isTrue);
    });

    test('colorFor returns distinct color pairs for light and dark themes', () {
      for (final level in MoodLevel.values) {
        expect(level.colorFor(Brightness.light), level.color);
        expect(level.colorFor(Brightness.dark), level.darkColor);
        expect(level.color != level.darkColor, isTrue);
      }
    });

    test('labelWith trims custom label and ignores empty or missing keys', () {
      expect(MoodLevel.awful.labelWith({1: '  Rough  '}), 'Rough');
      expect(MoodLevel.low.labelWith({2: '\t\n'}), 'Low');
      expect(MoodLevel.okay.labelWith({}), 'Okay');
      expect(MoodLevel.good.labelWith(null), 'Good');
    });

    test('defaultLabels returns unmodifiable-safe fresh map copy', () {
      final map = MoodLevel.defaultLabels;
      map[1] = 'Changed';
      expect(MoodLevel.awful.defaultLabel, 'Awful');
      expect(MoodLevel.defaultLabels[1], 'Awful');
    });
  });
}
