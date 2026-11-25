import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';

void main() {
  final ts = DateTime(2026, 11, 25, 20, 0);

  group('InMemoryMoodRepository search and tag matrix', () {
    late InMemoryMoodRepository repo;

    setUp(() async {
      repo = InMemoryMoodRepository();
      await repo.init();
      await repo.upsertEntry(
        MoodEntry(
          dateKey: '2026-11-20',
          mood: 1,
          note: 'Rough sleep',
          tags: const ['Sleep'],
          createdAt: ts,
          updatedAt: ts,
        ),
      );
      await repo.upsertEntry(
        MoodEntry(
          dateKey: '2026-11-22',
          mood: 3,
          note: 'Average workday',
          tags: const ['Work'],
          createdAt: ts,
          updatedAt: ts,
        ),
      );
      await repo.upsertEntry(
        MoodEntry(
          dateKey: '2026-11-25',
          mood: 5,
          note: 'Lunch with friends',
          tags: const ['Friends', 'Health'],
          createdAt: ts,
          updatedAt: ts,
        ),
      );
    });

    test('searchEntries is case-insensitive across notes, tags, and labels', () async {
      expect((await repo.searchEntries(query: 'LUNCH')).length, 1);
      expect((await repo.searchEntries(query: 'health')).length, 1);
      expect((await repo.searchEntries(query: 'awful')).length, 1);
      expect((await repo.searchEntries(query: '2026-11-22')).length, 1);
    });

    test('searchEntries combines moodFilter and tagFilter accurately', () async {
      expect(
        (await repo.searchEntries(moodFilter: 5, tagFilter: 'friends')).length,
        1,
      );
      expect(
        await repo.searchEntries(moodFilter: 1, tagFilter: 'Friends'),
        isEmpty,
      );
    });

    test('addTag rejects blank or whitespace-only tag names', () async {
      expect(() => repo.addTag('   '), throwsArgumentError);
    });

    test('deleteEntryByDate ignores non-existent date keys cleanly', () async {
      await repo.deleteEntryByDate('2026-01-01');
      expect((await repo.getAllEntries()).length, 3);
    });
  });
}
