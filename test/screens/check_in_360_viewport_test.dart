import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/screens/check_in_screen.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  testWidgets('CheckInScreen validates and saves cleanly on 360x740 viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = MoodController(
      repository: InMemoryMoodRepository(),
      notificationService: NoopNotificationService(),
      clock: () => DateTime(2026, 11, 25, 20, 0),
    );
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(
        home: CheckInScreen(
          controller: controller,
          initialDate: DateTime(2026, 11, 24),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('mood-option-4')));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('save-checkin-button')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('save-checkin-button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('save-checkin-button')));
    await tester.pump();

    expect(controller.entries.length, 1);
    expect(controller.entries.first.dateKey, '2026-11-24');
  });
}
