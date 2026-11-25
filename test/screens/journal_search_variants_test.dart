import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/screens/journal_screen.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  testWidgets('JournalScreen searches by custom mood label and date prefix', (
    tester,
  ) async {
    final now = DateTime(2026, 11, 25, 20, 0);
    final controller = MoodController(
      repository: InMemoryMoodRepository(),
      notificationService: NoopNotificationService(),
      clock: () => now,
    );
    await controller.load();
    await controller.updateMoodLabel(5, 'Radiant');
    await controller.saveCheckIn(
      date: DateTime(2026, 10, 15),
      mood: 3,
      note: '',
    );
    await controller.saveCheckIn(
      date: DateTime(2026, 11, 25),
      mood: 5,
      note: 'Peaceful day',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: JournalScreen(
            controller: controller,
            onEntryTap: (_) {},
            onNewCheckInTap: () {},
          ),
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const ValueKey('journal-search-field')),
      'radiant',
    );
    await tester.pump();
    expect(find.text('Peaceful day'), findsOneWidget);
    expect(find.text('Showing 1 of 2 entries'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('journal-search-field')),
      '2026-10',
    );
    await tester.pump();
    expect(find.text('Peaceful day'), findsNothing);
    expect(find.text('Showing 1 of 2 entries'), findsOneWidget);
  });
}
