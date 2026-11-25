import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/main.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  group('HomeShell navigation flow', () {
    testWidgets('navigates all 4 tabs and completes a check-in end-to-end', (
      tester,
    ) async {
      final controller = MoodController(
        repository: InMemoryMoodRepository(),
        notificationService: NoopNotificationService(),
        clock: () => DateTime(2026, 11, 25, 20, 0),
      );
      await controller.load();

      await tester.pumpWidget(MoodLogApp(controller: controller));
      await tester.pump();

      // Open Check-In from FAB
      await tester.tap(find.byKey(const ValueKey('home-checkin-fab')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('mood-option-5')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const ValueKey('journal-note-field')),
        'End to end check-in works!',
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('save-checkin-button')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('save-checkin-button')),
      );
      await tester.tap(find.byKey(const ValueKey('save-checkin-button')));
      await tester.pumpAndSettle();

      expect(find.text('Today is checked in'), findsOneWidget);

      // Navigate to Journal
      await tester.tap(find.text('Journal'));
      await tester.pump();
      expect(find.text('End to end check-in works!'), findsWidgets);

      // Navigate to Patterns
      await tester.tap(find.text('Patterns'));
      await tester.pump();
      expect(find.text('November 2026'), findsOneWidget);

      // Navigate to Settings
      await tester.tap(find.text('Settings'));
      await tester.pump();
      expect(find.text('Daily Reminder'), findsOneWidget);
    });
  });
}
