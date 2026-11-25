import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';

void main() {
  late InMemoryMoodRepository repo;
  final ts = DateTime(2026, 11, 25, 20, 0);

  setUp(() async {
    repo = InMemoryMoodRepository();
    await repo.init();
  });

  group('InMemoryMoodRepository', () {
    test('starts completely empty of entries with 6 default tags', () async {
      expect(await repo.getAllEntries(), isEmpty);
      final tags = await repo.getTags();
      expect(tags.length, 6);
      expect(tags.every((t) => t.isDefault), isTrue);
    });

    test('upsertEntry inserts and updates single entry per dateKey', () async {
      await repo.upsertEntry(
        MoodEntry(
          dateKey: '2026-11-25',
          mood: 3,
          note: 'First pass',
          tags: const ['Work'],
          createdAt: ts,
          updatedAt: ts,
        ),
      );
      final updated = await repo.upsertEntry(
        MoodEntry(
          dateKey: '2026-11-25',
          mood: 5,
          note: 'Much better evening',
          tags: const ['Friends'],
          createdAt: ts.add(const Duration(hours: 2)),
          updatedAt: ts.add(const Duration(hours: 2)),
        ),
      );

      final all = await repo.getAllEntries();
      expect(all.length, 1);
      expect(updated.mood, 5);
      expect(updated.createdAt, ts);
      expect((await repo.getEntryByDate('2026-11-25'))?.note, 'Much better evening');
    });

    test('searchEntries filters by query text, mood, and tag', () async {
      await repo.upsertEntry(
        MoodEntry(
          dateKey: '2026-11-24',
          mood: 2,
          note: 'Rainy commute',
          tags: const ['Work'],
          createdAt: ts,
          updatedAt: ts,
        ),
      );
      await repo.upsertEntry(
        MoodEntry(
          dateKey: '2026-11-25',
          mood: 5,
          note: 'Sunny morning jog',
          tags: const ['Exercise'],
          createdAt: ts,
          updatedAt: ts,
        ),
      );

      expect((await repo.searchEntries(query: 'jog')).length, 1);
      expect((await repo.searchEntries(query: 'great')).length, 1);
      expect((await repo.searchEntries(moodFilter: 2)).length, 1);
      expect((await repo.searchEntries(tagFilter: 'Exercise')).length, 1);
    });

    test('addTag avoids duplicates case-insensitively and preserves defaults on delete', () async {
      final created = await repo.addTag('Reading', now: ts);
      final duplicate = await repo.addTag(' reading ', now: ts);
      expect(created.id, duplicate.id);
      expect((await repo.getTags()).length, 7);

      await repo.deleteCustomTag('Work'); // default tag should remain
      await repo.deleteCustomTag('Reading');
      final tags = await repo.getTags();
      expect(tags.length, 6);
      expect(tags.any((t) => t.name == 'Work'), isTrue);
      expect(tags.any((t) => t.name == 'Reading'), isFalse);
    });

    test('clearAllData removes entries, custom tags, and resets settings', () async {
      await repo.upsertEntry(
        MoodEntry(
          dateKey: '2026-11-25',
          mood: 4,
          createdAt: ts,
          updatedAt: ts,
        ),
      );
      await repo.addTag('Cooking');
      await repo.saveSettings(AppSettings(reminderEnabled: false));

      await repo.clearAllData();
      expect(await repo.getAllEntries(), isEmpty);
      expect((await repo.getTags()).length, 6);
      expect((await repo.getSettings()).reminderEnabled, isTrue);
    });
  });
}
