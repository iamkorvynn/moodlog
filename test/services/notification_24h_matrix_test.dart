import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/services/notification_service.dart';

void main() {
  group('Notification 24-hour scheduling matrix', () {
    final anchor = DateTime(2026, 11, 25, 12, 0);

    for (var hour = 0; hour < 24; hour++) {
      test('computeNextReminderDateTime resolves hour $hour relative to noon', () {
        final next = computeNextReminderDateTime(
          hour: hour,
          minute: 0,
          now: anchor,
        );
        if (hour <= 12) {
          expect(next.day, 26);
        } else {
          expect(next.day, 25);
        }
        expect(next.hour, hour);
        expect(next.minute, 0);
      });
    }
  });
}
