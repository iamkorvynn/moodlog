import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  test('MoodController exposes weekdayAverages, tagFrequencies, tagCorrelations, and series', () async {
    final now = DateTime(2026, 11, 25, 20, 0);
    final controller = MoodController(
      repository: InMemoryMoodRepository(),
      notificationService: NoopNotificationService(),
      clock: () => now,
    );
    await controller.load();

    await controller.saveCheckIn(
      date: DateTime(2026, 11, 23),
      mood: 2,
      tags: ['Work'],
    );
    await controller.saveCheckIn(
      date: DateTime(2026, 11, 25),
      mood: 5,
      tags: ['Exercise'],
    );

    expect(controller.weekdayAverages.length, 2);
    expect(controller.tagFrequencies.length, 2);
    expect(controller.tagCorrelations.length, 2);
    expect(controller.moodSeries(7).length, 7);
    expect(controller.moodSeries(30).length, 30);
    expect(
      controller.filterEntries(query: 'Exercise').single.dateKey,
      '2026-11-25',
    );
  });
}
