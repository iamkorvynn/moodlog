import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/main.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  testWidgets('HomeShell FAB switches from Check In to Edit Today and hides on Settings', (
    tester,
  ) async {
    final now = DateTime(2026, 11, 25, 20, 0);
    final controller = MoodController(
      repository: InMemoryMoodRepository(),
      notificationService: NoopNotificationService(),
      clock: () => now,
    );
    await controller.load();

    await tester.pumpWidget(MoodLogApp(controller: controller));
    await tester.pump();

    expect(find.text('Check In'), findsOneWidget);

    await controller.saveCheckIn(date: now, mood: 4);
    await tester.pump();
    expect(find.text('Edit Today'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home-checkin-fab')), findsNothing);
  });
}
