import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_level.dart';

void main() {
  test('MoodLevel.values are ordered strictly 1..5 with distinct icons', () {
    final scores = MoodLevel.values.map((m) => m.score).toList();
    final icons = MoodLevel.values.map((m) => m.icon).toSet();
    expect(scores, [1, 2, 3, 4, 5]);
    expect(icons.length, 5);
    for (var i = -10; i <= 10; i++) {
      final level = MoodLevel.fromScore(i);
      expect(level.score, inInclusiveRange(1, 5));
    }
  });
}
