import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';

void main() {
  final ts = DateTime(2026, 11, 25, 18, 0);

  group('MoodEntry.wordCount', () {
    test('returns 0 for empty or whitespace-only notes', () {
      expect(
        MoodEntry(dateKey: '2026-11-25', mood: 3, note: '', createdAt: ts, updatedAt: ts).wordCount,
        0,
      );
      expect(
        MoodEntry(dateKey: '2026-11-25', mood: 3, note: '   \n\t  ', createdAt: ts, updatedAt: ts).wordCount,
        0,
      );
    });

    test('counts single and multi-line words accurately', () {
      final single = MoodEntry(
        dateKey: '2026-11-25',
        mood: 4,
        note: 'Peaceful',
        createdAt: ts,
        updatedAt: ts,
      );
      final multi = MoodEntry(
        dateKey: '2026-11-25',
        mood: 5,
        note: 'Walked outside.\nSlept eight hours!',
        createdAt: ts,
        updatedAt: ts,
      );
      expect(single.wordCount, 1);
      expect(multi.wordCount, 5);
    });
  });
}
