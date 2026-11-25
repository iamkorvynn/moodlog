import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';

void main() {
  final created = DateTime(2026, 11, 25, 9, 0);
  final updated = DateTime(2026, 11, 25, 21, 0);

  group('MoodEntry', () {
    test('constructs with defaults and parses date', () {
      final entry = MoodEntry(
        dateKey: '2026-11-25',
        mood: 4,
        createdAt: created,
        updatedAt: updated,
      );
      expect(entry.id, isNull);
      expect(entry.note, '');
      expect(entry.tags, isEmpty);
      expect(entry.hasNote, isFalse);
      expect(entry.date, DateTime(2026, 11, 25));
    });

    test('hasNote ignores whitespace-only notes', () {
      final blank = MoodEntry(
        dateKey: '2026-11-25',
        mood: 3,
        note: '   \n\t  ',
        createdAt: created,
        updatedAt: updated,
      );
      final filled = blank.copyWith(note: 'Walked in the park.');
      expect(blank.hasNote, isFalse);
      expect(filled.hasNote, isTrue);
    });

    test('throws FormatException on malformed dateKey', () {
      final entry = MoodEntry(
        dateKey: '20261125',
        mood: 3,
        createdAt: created,
        updatedAt: updated,
      );
      expect(() => entry.date, throwsFormatException);
    });

    test('toMap and fromMap round-trip accurately', () {
      final entry = MoodEntry(
        id: 7,
        dateKey: '2026-11-24',
        mood: 5,
        note: 'Great sleep and morning run.',
        tags: const ['Sleep', 'Exercise'],
        createdAt: created,
        updatedAt: updated,
      );
      final map = entry.toMap();
      final decoded = MoodEntry.fromMap(map);
      expect(decoded, entry);
    });

    test('fromMap clamps invalid mood values into 1..5', () {
      final decodedHigh = MoodEntry.fromMap({
        'id': 1,
        'date_key': '2026-11-25',
        'mood': 9,
        'note': '',
        'tags_json': '[]',
        'created_at': created.toIso8601String(),
        'updated_at': updated.toIso8601String(),
      });
      final decodedLow = MoodEntry.fromMap({
        'id': 2,
        'date_key': '2026-11-24',
        'mood': -1,
        'note': null,
        'tags_json': null,
        'created_at': created.toIso8601String(),
        'updated_at': updated.toIso8601String(),
      });
      expect(decodedHigh.mood, 5);
      expect(decodedLow.mood, 1);
      expect(decodedLow.tags, isEmpty);
    });

    test('toJson and fromJson round-trip accurately', () {
      final entry = MoodEntry(
        dateKey: '2026-11-20',
        mood: 2,
        note: 'Long commute.',
        tags: const ['Work'],
        createdAt: created,
        updatedAt: updated,
      );
      final json = entry.toJson();
      final restored = MoodEntry.fromJson(json);
      expect(restored, entry);
    });

    test('copyWith updates fields and clearId resets id', () {
      final entry = MoodEntry(
        id: 4,
        dateKey: '2026-11-25',
        mood: 3,
        note: 'Initial',
        tags: const ['Work'],
        createdAt: created,
        updatedAt: created,
      );
      final updatedEntry = entry.copyWith(
        clearId: true,
        mood: 4,
        note: 'Better evening',
        tags: ['Work', 'Friends'],
        updatedAt: updated,
      );
      expect(updatedEntry.id, isNull);
      expect(updatedEntry.mood, 4);
      expect(updatedEntry.note, 'Better evening');
      expect(updatedEntry.tags, ['Work', 'Friends']);
      expect(updatedEntry.updatedAt, updated);
    });

    test('equality and hashCode compare tags element-wise', () {
      final a = MoodEntry(
        id: 1,
        dateKey: '2026-11-25',
        mood: 4,
        tags: const ['Sleep', 'Health'],
        createdAt: created,
        updatedAt: updated,
      );
      final b = MoodEntry(
        id: 1,
        dateKey: '2026-11-25',
        mood: 4,
        tags: const ['Sleep', 'Health'],
        createdAt: created,
        updatedAt: updated,
      );
      final c = a.copyWith(tags: ['Sleep']);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == c, isFalse);
    });
  });
}
