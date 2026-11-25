import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';

void main() {
  final ts1 = DateTime(2026, 11, 20, 8, 30);
  final ts2 = DateTime(2026, 11, 20, 21, 15);

  group('MoodEntry edge cases', () {
    test('fromMap recovers gracefully from malformed tags_json', () {
      final entry = MoodEntry.fromMap({
        'id': 1,
        'date_key': '2026-11-25',
        'mood': 4,
        'note': 'Recovered',
        'tags_json': '{not-valid-json',
        'created_at': ts1.toIso8601String(),
        'updated_at': ts2.toIso8601String(),
      });
      expect(entry.tags, isEmpty);
      expect(entry.note, 'Recovered');
    });

    test('fromMap recovers gracefully when tags_json decodes to non-list', () {
      final entry = MoodEntry.fromMap({
        'id': 2,
        'date_key': '2026-11-25',
        'mood': 3,
        'note': '',
        'tags_json': '{"tag":"Work"}',
        'created_at': ts1.toIso8601String(),
        'updated_at': ts2.toIso8601String(),
      });
      expect(entry.tags, isEmpty);
    });

    test('fromJson clamps out-of-range moods and defaults missing fields', () {
      final high = MoodEntry.fromJson({
        'dateKey': '2026-11-25',
        'mood': 12.6,
        'createdAt': ts1.toIso8601String(),
        'updatedAt': ts2.toIso8601String(),
      });
      final low = MoodEntry.fromJson({
        'dateKey': '2026-11-24',
        'mood': -5,
        'note': null,
        'tags': null,
        'createdAt': ts1.toIso8601String(),
        'updatedAt': ts2.toIso8601String(),
      });
      expect(high.mood, 5);
      expect(high.note, '');
      expect(high.tags, isEmpty);
      expect(low.mood, 1);
    });

    test('copyWith preserves original fields when omitted', () {
      final entry = MoodEntry(
        id: 10,
        dateKey: '2026-11-25',
        mood: 4,
        note: 'Original note',
        tags: const ['Sleep', 'Health'],
        createdAt: ts1,
        updatedAt: ts2,
      );
      final copy = entry.copyWith();
      expect(copy, entry);
      expect(copy.hashCode, entry.hashCode);
    });

    test('copyWith updates dateKey, createdAt, and clearId independently', () {
      final entry = MoodEntry(
        id: 5,
        dateKey: '2026-11-20',
        mood: 2,
        createdAt: ts1,
        updatedAt: ts1,
      );
      final moved = entry.copyWith(
        clearId: true,
        dateKey: '2026-11-21',
        createdAt: ts2,
      );
      expect(moved.id, isNull);
      expect(moved.dateKey, '2026-11-21');
      expect(moved.createdAt, ts2);
      expect(moved.updatedAt, ts1);
    });

    test('equality distinguishes different tag orders, notes, moods, and dates', () {
      final base = MoodEntry(
        id: 1,
        dateKey: '2026-11-25',
        mood: 4,
        note: 'Walk',
        tags: const ['A', 'B'],
        createdAt: ts1,
        updatedAt: ts2,
      );
      expect(base == base.copyWith(tags: ['B', 'A']), isFalse);
      expect(base == base.copyWith(note: 'Run'), isFalse);
      expect(base == base.copyWith(mood: 5), isFalse);
      expect(base == base.copyWith(dateKey: '2026-11-24'), isFalse);
      expect(base == base.copyWith(id: 2), isFalse);
    });

    test('date getter parses leap-day dateKey cleanly', () {
      final leap = MoodEntry(
        dateKey: '2024-02-29',
        mood: 5,
        createdAt: ts1,
        updatedAt: ts1,
      );
      expect(leap.date, DateTime(2024, 2, 29));
    });
  });
}
