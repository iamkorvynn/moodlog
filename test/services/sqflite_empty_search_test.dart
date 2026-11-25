import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/services/sqflite_mood_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  test('SqfliteMoodRepository searchEntries returns empty list on empty DB', () async {
    final repo = SqfliteMoodRepository(
      databaseFactory: databaseFactoryFfi,
      dbPath: inMemoryDatabasePath,
    );
    await repo.init();

    expect(await repo.searchEntries(), isEmpty);
    expect(await repo.searchEntries(query: 'anything'), isEmpty);
    expect(await repo.searchEntries(moodFilter: 5, tagFilter: 'Work'), isEmpty);
    await repo.close();
  });
}
