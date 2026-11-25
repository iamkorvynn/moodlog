import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';

void main() {
  final baseTime = DateTime(2026, 11, 25, 20, 0);

  group('MoodEntry serialization matrix', () {
    for (var score = 1; score <= 5; score++) {
      test('round-trips map and JSON for mood score $score', () {
        final entry = MoodEntry(
          id: score,
          dateKey: '2026-11-2$score',
          mood: score,
          note: 'Reflection for level $score',
          tags: ['Work', 'Tag$score'],
          createdAt: baseTime,
          updatedAt: baseTime.add(Duration(minutes: score)),
        );

        final fromMap = MoodEntry.fromMap(entry.toMap());
        final fromJson = MoodEntry.fromJson(entry.toJson());
        expect(fromMap, entry);
        expect(fromJson, entry.copyWith(clearId: true));
      });
    }

    for (final noteCase in [
      (note: '', hasNote: false, words: 0),
      (note: '   ', hasNote: false, words: 0),
      (note: 'One', hasNote: true, words: 1),
      (note: 'Two words', hasNote: true, words: 2),
      (note: 'Short calm evening journal note.', hasNote: true, words: 5),
    ]) {
      test('evaluates hasNote=${noteCase.hasNote} and wordCount=${noteCase.words} for "${noteCase.note}"', () {
        final entry = MoodEntry(
          dateKey: '2026-11-25',
          mood: 4,
          note: noteCase.note,
          createdAt: baseTime,
          updatedAt: baseTime,
        );
        expect(entry.hasNote, noteCase.hasNote);
        expect(entry.wordCount, noteCase.words);
      });
    }

    test('toString includes dateKey, mood, tags, and word count', () {
      final entry = MoodEntry(
        dateKey: '2026-11-25',
        mood: 5,
        note: 'Sunny walk outside',
        tags: const ['Exercise'],
        createdAt: baseTime,
        updatedAt: baseTime,
      );
      final text = entry.toString();
      expect(text, contains('2026-11-25'));
      expect(text, contains('mood: 5'));
      expect(text, contains('Exercise'));
      expect(text, contains('words: 3'));
    });
  });
}
