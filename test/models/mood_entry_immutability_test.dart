import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';

void main() {
  final ts = DateTime(2026, 11, 25, 18, 0);

  group('MoodEntry immutability', () {
    test('tags list returned from fromMap and copyWith is unmodifiable', () {
      final entry = MoodEntry(
        dateKey: '2026-11-25',
        mood: 4,
        tags: const ['Work'],
        createdAt: ts,
        updatedAt: ts,
      );
      final copied = entry.copyWith(tags: ['Sleep']);
      final fromMap = MoodEntry.fromMap(entry.toMap());

      expect(() => copied.tags.add('X'), throwsUnsupportedError);
      expect(() => fromMap.tags.add('X'), throwsUnsupportedError);
    });

    test('asserts mood score stays in 1..5 in debug mode', () {
      expect(
        () => MoodEntry(
          dateKey: '2026-11-25',
          mood: 0,
          createdAt: ts,
          updatedAt: ts,
        ),
        throwsAssertionError,
      );
      expect(
        () => MoodEntry(
          dateKey: '2026-11-25',
          mood: 6,
          createdAt: ts,
          updatedAt: ts,
        ),
        throwsAssertionError,
      );
    });
  });
}
