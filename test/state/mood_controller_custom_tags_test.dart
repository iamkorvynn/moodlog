import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  test('MoodController deduplicates custom tags and keeps entry history on tag delete', () async {
    final now = DateTime(2026, 11, 25, 20, 0);
    final controller = MoodController(
      repository: InMemoryMoodRepository(),
      notificationService: NoopNotificationService(),
      clock: () => now,
    );
    await controller.load();

    await controller.addCustomTag('Meditation');
    await controller.addCustomTag('meditation');
    expect(
      controller.tags.where((t) => t.name.toLowerCase() == 'meditation').length,
      1,
    );

    await controller.saveCheckIn(
      date: now,
      mood: 5,
      tags: ['Meditation'],
    );
    await controller.deleteCustomTag('Meditation');
    expect(controller.tags.any((t) => t.name == 'Meditation'), isFalse);
    expect(controller.todayEntry?.tags, ['Meditation']);
  });
}
