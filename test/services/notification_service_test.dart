import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/services/notification_service.dart';

void main() {
  group('computeNextReminderDateTime', () {
    test('schedules today when chosen time is still ahead', () {
      final now = DateTime(2026, 11, 25, 18, 30);
      final next = computeNextReminderDateTime(
        hour: 21,
        minute: 0,
        now: now,
      );
      expect(next, DateTime(2026, 11, 25, 21, 0));
    });

    test('schedules tomorrow when chosen time has already passed', () {
      final now = DateTime(2026, 11, 25, 21, 15);
      final next = computeNextReminderDateTime(
        hour: 21,
        minute: 0,
        now: now,
      );
      expect(next, DateTime(2026, 11, 26, 21, 0));
    });

    test('schedules tomorrow when current time equals reminder minute', () {
      final now = DateTime(2026, 11, 25, 21, 0);
      final next = computeNextReminderDateTime(
        hour: 21,
        minute: 0,
        now: now,
      );
      expect(next, DateTime(2026, 11, 26, 21, 0));
    });
  });

  group('NoopNotificationService', () {
    test('tracks initialization, scheduling, cancellation, and test notifications', () async {
      final service = NoopNotificationService();
      await service.init();
      expect(service.initialized, isTrue);
      expect(await service.requestPermissions(), isTrue);

      await service.scheduleDailyReminder(hour: 20, minute: 30);
      expect(service.scheduledHour, 20);
      expect(service.scheduledMinute, 30);
      expect(service.scheduleCount, 1);

      await service.showTestNotification();
      expect(service.testNotificationCount, 1);

      await service.cancelDailyReminder();
      expect(service.scheduledHour, isNull);
      expect(service.cancelCount, 1);
    });
  });
}
