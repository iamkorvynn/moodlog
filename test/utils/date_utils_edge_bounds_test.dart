import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/utils/date_utils.dart';

void main() {
  group('MoodDateUtils edge bounds', () {
    test('dateOnly strips hour, minute, second, and millisecond components', () {
      final raw = DateTime(2026, 11, 25, 23, 59, 59, 999);
      expect(MoodDateUtils.dateOnly(raw), DateTime(2026, 11, 25));
    });

    test('daysBetween counts 366 days across leap year 2024', () {
      expect(
        MoodDateUtils.daysBetween(DateTime(2024, 1, 1), DateTime(2025, 1, 1)),
        366,
      );
      expect(
        MoodDateUtils.daysBetween(DateTime(2025, 1, 1), DateTime(2026, 1, 1)),
        365,
      );
    });
  });
}
