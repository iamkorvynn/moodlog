import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/screens/patterns_screen.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  testWidgets('PatternsScreen handles older entries with 0 entries in last 7 days', (
    tester,
  ) async {
    final now = DateTime(2026, 11, 25, 20, 0);
    final controller = MoodController(
      repository: InMemoryMoodRepository(),
      notificationService: NoopNotificationService(),
      clock: () => now,
    );
    await controller.load();
    await controller.saveCheckIn(date: DateTime(2026, 11, 5), mood: 4);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PatternsScreen(
            controller: controller,
            onDaySelected: (_) {},
          ),
        ),
      ),
    );

    await tester.scrollUntilVisible(
      find.text('No entries this week'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('No entries this week'), findsOneWidget);
  });
}
