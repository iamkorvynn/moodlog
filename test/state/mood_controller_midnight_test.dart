import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  group('MoodController midnight rollover, limits, and tag deduplication', () {
    test('clock advancing past midnight updates todayKey and todayEntry', () async {
      var now = DateTime(2026, 11, 24, 23, 55);
      final controller = MoodController(
        repository: InMemoryMoodRepository(),
        notificationService: NoopNotificationService(),
        clock: () => now,
      );
      await controller.load();
      await controller.saveCheckIn(date: now, mood: 4, note: 'Nov 24 night');
      expect(controller.todayEntry?.dateKey, '2026-11-24');

      now = DateTime(2026, 11, 25, 0, 5);
      expect(controller.todayKey, '2026-11-25');
      expect(controller.todayEntry, isNull);
      expect(controller.streakInfo.currentStreak, 1);
      expect(controller.streakInfo.checkedInToday, isFalse);
    });

    test('recentEntries respects limit even when fewer or more entries exist', () async {
      final now = DateTime(2026, 11, 25, 20, 0);
      final controller = MoodController(
        repository: InMemoryMoodRepository(),
        notificationService: NoopNotificationService(),
        clock: () => now,
      );
      await controller.load();
      expect(controller.recentEntries(limit: 4), isEmpty);

      for (var d = 20; d <= 25; d++) {
        await controller.saveCheckIn(date: DateTime(2026, 11, d), mood: 4);
      }
      expect(controller.recentEntries(limit: 3).length, 3);
      expect(controller.recentEntries(limit: 3).first.dateKey, '2026-11-25');
    });

    test('saveCheckIn trims and deduplicates tags cleanly', () async {
      final now = DateTime(2026, 11, 25, 20, 0);
      final controller = MoodController(
        repository: InMemoryMoodRepository(),
        notificationService: NoopNotificationService(),
        clock: () => now,
      );
      await controller.load();

      final saved = await controller.saveCheckIn(
        date: now,
        mood: 5,
        note: '  Trimmed note  ',
        tags: [' Work ', '', 'Work', 'Sleep '],
      );
      expect(saved.note, 'Trimmed note');
      expect(saved.tags, ['Work', 'Sleep']);
    });
  });
}
