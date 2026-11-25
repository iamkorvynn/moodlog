import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';

void main() {
  group('InMemoryMoodRepository ordering and retention', () {
    test('getAllEntries always returns entries sorted newest dateKey first', () async {
      final repo = InMemoryMoodRepository();
      await repo.init();
      final ts = DateTime(2026, 11, 25);

      for (final key in ['2026-11-10', '2026-11-25', '2026-11-18', '2026-11-01']) {
        await repo.upsertEntry(
          MoodEntry(dateKey: key, mood: 4, createdAt: ts, updatedAt: ts),
        );
      }

      final entries = await repo.getAllEntries();
      expect(
        entries.map((e) => e.dateKey).toList(),
        ['2026-11-25', '2026-11-18', '2026-11-10', '2026-11-01'],
      );
    });
  });
}
