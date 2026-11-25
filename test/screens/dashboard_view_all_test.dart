import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/main.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  testWidgets('Dashboard View all button switches to Journal tab', (
    tester,
  ) async {
    final now = DateTime(2026, 11, 25, 20, 0);
    final controller = MoodController(
      repository: InMemoryMoodRepository(),
      notificationService: NoopNotificationService(),
      clock: () => now,
    );
    await controller.load();
    await controller.saveCheckIn(
      date: now,
      mood: 4,
      note: 'Visible in journal',
    );

    await tester.pumpWidget(MoodLogApp(controller: controller));
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('View all'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('View all'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View all'));
    await tester.pump();

    expect(find.byKey(const ValueKey('journal-search-field')), findsOneWidget);
  });
}
