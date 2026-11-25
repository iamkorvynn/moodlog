import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  group('Notification permission flows', () {
    test('MoodController enables reminder when permission is granted', () async {
      final notifications = NoopNotificationService()..permissionGranted = true;
      final controller = MoodController(
        repository: InMemoryMoodRepository(),
        notificationService: notifications,
      );
      await controller.load();

      final ok = await controller.updateReminder(
        enabled: true,
        hour: 21,
        minute: 15,
      );
      expect(ok, isTrue);
      expect(controller.settings.reminderEnabled, isTrue);
      expect(notifications.scheduledHour, 21);
      expect(notifications.scheduledMinute, 15);
    });

    test('MoodController sends test notification via NotificationService', () async {
      final notifications = NoopNotificationService();
      final controller = MoodController(
        repository: InMemoryMoodRepository(),
        notificationService: notifications,
      );
      await controller.load();

      await controller.sendTestReminder();
      expect(notifications.testNotificationCount, 1);
    });
  });
}
