import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/screens/check_in_screen.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  testWidgets('CheckInScreen clear-note button clears note and hides itself', (
    tester,
  ) async {
    final controller = MoodController(
      repository: InMemoryMoodRepository(),
      notificationService: NoopNotificationService(),
      clock: () => DateTime(2026, 11, 25, 20, 0),
    );
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(home: CheckInScreen(controller: controller)),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey('clear-note-button')), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('journal-note-field')),
      'Draft reflection to clear',
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('clear-note-button')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('clear-note-button')));
    await tester.pump();
    expect(find.text('Draft reflection to clear'), findsNothing);
    expect(find.byKey(const ValueKey('clear-note-button')), findsNothing);
  });
}
