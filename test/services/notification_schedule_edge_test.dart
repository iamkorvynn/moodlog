import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/services/notification_service.dart';

void main() {
  group('Notification scheduling edge cases', () {
    test('computeNextReminderDateTime clamps invalid hours and minutes', () {
      final now = DateTime(2026, 11, 25, 10, 0);
      expect(
        computeNextReminderDateTime(hour: -4, minute: -10, now: now),
        DateTime(2026, 11, 26, 0, 0),
      );
      expect(
        computeNextReminderDateTime(hour: 30, minute: 90, now: now),
        DateTime(2026, 11, 25, 23, 59),
      );
    });

    test('computeNextReminderDateTime advances by 1 minute threshold cleanly', () {
      final before = DateTime(2026, 11, 25, 20, 59, 59);
      final after = DateTime(2026, 11, 25, 21, 0, 1);
      expect(
        computeNextReminderDateTime(hour: 21, minute: 0, now: before),
        DateTime(2026, 11, 25, 21, 0),
      );
      expect(
        computeNextReminderDateTime(hour: 21, minute: 0, now: after),
        DateTime(2026, 11, 26, 21, 0),
      );
    });

    test('NoopNotificationService tracks repeated schedule and cancel cycles', () async {
      final service = NoopNotificationService();
      await service.init();
      await service.scheduleDailyReminder(hour: 19, minute: 30);
      await service.scheduleDailyReminder(hour: 21, minute: 15);
      expect(service.scheduleCount, 2);
      expect(service.scheduledHour, 21);
      expect(service.scheduledMinute, 15);

      await service.cancelDailyReminder();
      await service.cancelDailyReminder();
      expect(service.cancelCount, 2);
      expect(service.scheduledHour, isNull);
    });
  });
}
