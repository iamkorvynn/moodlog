import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/main.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  group('Narrow 360px phone layout across all 4 tabs', () {
    testWidgets('Journal, Patterns, and Settings render without overflow at 360x740', (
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
      await controller.saveCheckIn(
        date: DateTime(2026, 11, 24),
        mood: 3,
        note: 'Steady work day',
        tags: ['Work'],
      );
      await controller.saveCheckIn(
        date: DateTime(2026, 11, 25),
        mood: 5,
        note: 'Evening run with friends',
        tags: ['Exercise', 'Friends'],
      );

      await tester.pumpWidget(MoodLogApp(controller: controller));
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Journal'));
      await tester.pump();
      expect(find.byKey(const ValueKey('journal-search-field')), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Patterns'));
      await tester.pump();
      expect(find.text('November 2026'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Settings'));
      await tester.pump();
      expect(find.text('Daily Reminder'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
