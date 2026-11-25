import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/services/sqflite_mood_repository.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late Directory tempDir;
  late String dbPath;
  final ts = DateTime(2026, 11, 25, 20, 30);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('moodlog_sqlite_test_');
    dbPath = p.join(tempDir.path, 'moodlog_test.db');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('SqfliteMoodRepository disk persistence', () {
    test('persists entries, custom tags, and settings across close and reopen', () async {
      final repo1 = SqfliteMoodRepository(
        databaseFactory: databaseFactoryFfi,
        dbPath: dbPath,
      );
      await repo1.init();
      await repo1.upsertEntry(
        MoodEntry(
          dateKey: '2026-11-24',
          mood: 4,
          note: 'Calm evening',
          tags: const ['Sleep'],
          createdAt: ts,
          updatedAt: ts,
        ),
      );
      await repo1.addTag('Meditation', now: ts);
      await repo1.saveSettings(
        AppSettings(
          reminderEnabled: false,
          reminderHour: 22,
          reminderMinute: 15,
          moodLabels: {5: 'Radiant'},
          themePreference: AppThemePreference.dark,
        ),
      );
      await repo1.close();

      final repo2 = SqfliteMoodRepository(
        databaseFactory: databaseFactoryFfi,
        dbPath: dbPath,
      );
      await repo2.init();
      final entries = await repo2.getAllEntries();
      final tags = await repo2.getTags();
      final settings = await repo2.getSettings();
      await repo2.close();

      expect(entries.length, 1);
      expect(entries.first.note, 'Calm evening');
      expect(tags.any((t) => t.name == 'Meditation'), isTrue);
      expect(settings.reminderEnabled, isFalse);
      expect(settings.reminderHour, 22);
      expect(settings.themePreference, AppThemePreference.dark);
    });

    test('clearAllData persists empty entries across database reopen', () async {
      final repo1 = SqfliteMoodRepository(
        databaseFactory: databaseFactoryFfi,
        dbPath: dbPath,
      );
      await repo1.init();
      await repo1.upsertEntry(
        MoodEntry(dateKey: '2026-11-25', mood: 5, createdAt: ts, updatedAt: ts),
      );
      await repo1.addTag('Hiking', now: ts);
      await repo1.clearAllData();
      await repo1.close();

      final repo2 = SqfliteMoodRepository(
        databaseFactory: databaseFactoryFfi,
        dbPath: dbPath,
      );
      await repo2.init();
      expect(await repo2.getAllEntries(), isEmpty);
      expect((await repo2.getTags()).length, 6);
      await repo2.close();
    });

    test('searchEntries handles SQL wildcard characters safely', () async {
      final repo = SqfliteMoodRepository(
        databaseFactory: databaseFactoryFfi,
        dbPath: dbPath,
      );
      await repo.init();
      await repo.upsertEntry(
        MoodEntry(
          dateKey: '2026-11-25',
          mood: 4,
          note: '100% focused _today_',
          createdAt: ts,
          updatedAt: ts,
        ),
      );

      expect((await repo.searchEntries(query: '100%')).length, 1);
      expect((await repo.searchEntries(query: '_today_')).length, 1);
      expect((await repo.searchEntries(query: '2026-11')).length, 1);
      await repo.close();
    });
  });
}
