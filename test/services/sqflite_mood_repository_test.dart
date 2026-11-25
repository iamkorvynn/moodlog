import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/services/sqflite_mood_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late SqfliteMoodRepository repo;
  final ts = DateTime(2026, 11, 25, 21, 0);

  setUp(() async {
    repo = SqfliteMoodRepository(
      databaseFactory: databaseFactoryFfi,
      dbPath: inMemoryDatabasePath,
    );
    await repo.init();
  });

  tearDown(() async {
    await repo.close();
  });

  group('SqfliteMoodRepository', () {
    test('starts with zero entries and seeds 6 default tags only', () async {
      final entries = await repo.getAllEntries();
      final tags = await repo.getTags();
      expect(entries, isEmpty);
      expect(tags.length, 6);
      expect(
        tags.map((t) => t.name).toList(),
        ['Work', 'Family', 'Health', 'Friends', 'Sleep', 'Exercise'],
      );
    });

    test('upsertEntry enforces one entry per dateKey and updates cleanly', () async {
      final inserted = await repo.upsertEntry(
        MoodEntry(
          dateKey: '2026-11-25',
          mood: 3,
          note: 'Initial check-in',
          tags: const ['Work'],
          createdAt: ts,
          updatedAt: ts,
        ),
      );
      expect(inserted.id, isNotNull);

      final updated = await repo.upsertEntry(
        MoodEntry(
          dateKey: '2026-11-25',
          mood: 5,
          note: 'Evening update',
          tags: const ['Work', 'Exercise'],
          createdAt: ts.add(const Duration(hours: 1)),
          updatedAt: ts.add(const Duration(hours: 1)),
        ),
      );

      final all = await repo.getAllEntries();
      expect(all.length, 1);
      expect(updated.id, inserted.id);
      expect(updated.createdAt, ts);
      expect(updated.mood, 5);
      expect(updated.tags, ['Work', 'Exercise']);
    });

    test('getAllEntries orders newest dateKey first and deleteEntryByDate removes row', () async {
      await repo.upsertEntry(
        MoodEntry(
          dateKey: '2026-11-22',
          mood: 2,
          createdAt: ts,
          updatedAt: ts,
        ),
      );
      await repo.upsertEntry(
        MoodEntry(
          dateKey: '2026-11-25',
          mood: 4,
          createdAt: ts,
          updatedAt: ts,
        ),
      );
      await repo.upsertEntry(
        MoodEntry(
          dateKey: '2026-11-24',
          mood: 5,
          createdAt: ts,
          updatedAt: ts,
        ),
      );

      final ordered = await repo.getAllEntries();
      expect(
        ordered.map((e) => e.dateKey).toList(),
        ['2026-11-25', '2026-11-24', '2026-11-22'],
      );

      await repo.deleteEntryByDate('2026-11-24');
      expect(await repo.getEntryByDate('2026-11-24'), isNull);
      expect((await repo.getAllEntries()).length, 2);
    });

    test('searchEntries filters by note, tag, custom mood label, and mood score', () async {
      await repo.saveSettings(AppSettings(moodLabels: {5: 'Radiant'}));
      await repo.upsertEntry(
        MoodEntry(
          dateKey: '2026-11-23',
          mood: 2,
          note: 'Tired after work',
          tags: const ['Work', 'Sleep'],
          createdAt: ts,
          updatedAt: ts,
        ),
      );
      await repo.upsertEntry(
        MoodEntry(
          dateKey: '2026-11-25',
          mood: 5,
          note: 'Sunset walk',
          tags: const ['Exercise'],
          createdAt: ts,
          updatedAt: ts,
        ),
      );

      expect((await repo.searchEntries(query: 'sunset')).length, 1);
      expect((await repo.searchEntries(query: 'radiant')).length, 1);
      expect((await repo.searchEntries(query: 'sleep')).length, 1);
      expect((await repo.searchEntries(moodFilter: 2)).length, 1);
      expect((await repo.searchEntries(tagFilter: 'Exercise')).length, 1);
    });

    test('custom tags persist, deduplicate case-insensitively, and protect defaults', () async {
      final tag = await repo.addTag('Meditation', now: ts);
      final dup = await repo.addTag('meditation', now: ts);
      expect(dup.id, tag.id);
      expect((await repo.getTags()).length, 7);

      await repo.deleteCustomTag('Work');
      await repo.deleteCustomTag('Meditation');
      final remaining = await repo.getTags();
      expect(remaining.length, 6);
      expect(remaining.any((t) => t.name == 'Meditation'), isFalse);
    });

    test('saveSettings and getSettings persist preferences', () async {
      final custom = AppSettings(
        reminderEnabled: false,
        reminderHour: 20,
        reminderMinute: 15,
        moodLabels: {1: 'Heavy', 5: 'Blissful'},
        themePreference: AppThemePreference.dark,
      );
      await repo.saveSettings(custom);
      final loaded = await repo.getSettings();
      expect(loaded, custom);
    });

    test('clearAllData deletes entries, custom tags, and settings while preserving default tags', () async {
      await repo.upsertEntry(
        MoodEntry(
          dateKey: '2026-11-25',
          mood: 4,
          note: 'Good day',
          createdAt: ts,
          updatedAt: ts,
        ),
      );
      await repo.addTag('Journaling', now: ts);
      await repo.saveSettings(AppSettings(reminderEnabled: false));

      await repo.clearAllData();
      expect(await repo.getAllEntries(), isEmpty);
      expect((await repo.getTags()).length, 6);
      expect((await repo.getSettings()).reminderEnabled, isTrue);
    });
  });
}
