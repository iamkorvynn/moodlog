import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/services/sqflite_mood_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('SqfliteMoodRepository mood score CRUD matrix', () {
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

    for (var score = 1; score <= 5; score++) {
      test('inserts, reads, filters, and deletes mood score $score', () async {
        final key = '2026-11-1$score';
        await repo.upsertEntry(
          MoodEntry(
            dateKey: key,
            mood: score,
            note: 'Score $score note',
            tags: ['Work', 'Health'],
            createdAt: ts,
            updatedAt: ts,
          ),
        );

        final fetched = await repo.getEntryByDate(key);
        expect(fetched?.mood, score);
        expect((await repo.searchEntries(moodFilter: score)).length, 1);

        await repo.deleteEntryByDate(key);
        expect(await repo.getEntryByDate(key), isNull);
      });
    }
  });
}
