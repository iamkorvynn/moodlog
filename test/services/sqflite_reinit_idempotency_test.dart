import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/services/sqflite_mood_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('SqfliteMoodRepository init idempotency & tag casing', () {
    test('calling init multiple times does not duplicate default tags', () async {
      final repo = SqfliteMoodRepository(
        databaseFactory: databaseFactoryFfi,
        dbPath: inMemoryDatabasePath,
      );
      await repo.init();
      await repo.init();
      await repo.init();

      final tags = await repo.getTags();
      expect(tags.length, 6);
      await repo.close();
    });

    test('deleteCustomTag matches tag names case-insensitively', () async {
      final repo = SqfliteMoodRepository(
        databaseFactory: databaseFactoryFfi,
        dbPath: inMemoryDatabasePath,
      );
      await repo.init();
      await repo.addTag('Meditation');
      expect((await repo.getTags()).length, 7);

      await repo.deleteCustomTag('  MEDITATION  ');
      expect((await repo.getTags()).length, 6);
      await repo.close();
    });
  });
}
