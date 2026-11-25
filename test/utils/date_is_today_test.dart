import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/utils/date_utils.dart';

void main() {
  group('MoodDateUtils.isToday', () {
    final now = DateTime(2026, 11, 25, 19, 30);

    test('returns true for morning and midnight on the same calendar day', () {
      expect(MoodDateUtils.isToday(DateTime(2026, 11, 25, 0, 1), now: now), isTrue);
      expect(MoodDateUtils.isToday(DateTime(2026, 11, 25, 23, 59), now: now), isTrue);
    });

    test('returns false for yesterday and tomorrow', () {
      expect(MoodDateUtils.isToday(DateTime(2026, 11, 24, 23, 59), now: now), isFalse);
      expect(MoodDateUtils.isToday(DateTime(2026, 11, 26, 0, 0), now: now), isFalse);
    });
  });
}
