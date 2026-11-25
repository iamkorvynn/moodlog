import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/screens/patterns_screen.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  late MoodController controller;
  final now = DateTime(2026, 11, 25, 20, 0);

  setUp(() async {
    controller = MoodController(
      repository: InMemoryMoodRepository(),
      notificationService: NoopNotificationService(),
      clock: () => now,
    );
    await controller.load();
  });

  group('PatternsScreen analytics & calendar navigation', () {
    testWidgets('updates monthly summary row when navigating months', (
      tester,
    ) async {
      await controller.saveCheckIn(
        date: DateTime(2026, 10, 14),
        mood: 3,
      );
      await controller.saveCheckIn(
        date: DateTime(2026, 11, 24),
        mood: 5,
      );
      await controller.saveCheckIn(
        date: DateTime(2026, 11, 25),
        mood: 3,
      );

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
        find.byKey(const ValueKey('monthly-summary-row')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('November 2026: 2 check-ins'), findsOneWidget);
      expect(find.text('Avg 4.00 (3–5)'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('calendar-prev-month')),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('calendar-prev-month')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('calendar-prev-month')));
      await tester.pump();

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('monthly-summary-row')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('October 2026: 1 check-in'), findsOneWidget);
      expect(find.text('Avg 3.00 (3–3)'), findsOneWidget);
    });

    testWidgets('tapping a calendar day forwards selected date to callback', (
      tester,
    ) async {
      DateTime? picked;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PatternsScreen(
              controller: controller,
              onDaySelected: (d) => picked = d,
            ),
          ),
        ),
      );

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('calendar-day-2026-11-18')),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('calendar-day-2026-11-18')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('calendar-day-2026-11-18')));
      await tester.pump();

      expect(picked, DateTime(2026, 11, 18));
    });
  });
}
