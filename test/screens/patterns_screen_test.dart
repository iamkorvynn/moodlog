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

  group('PatternsScreen', () {
    testWidgets('shows calendar heatmap and empty insights prompt with 0 entries', (
      tester,
    ) async {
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

      expect(find.text('November 2026'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Patterns unlock as you check in'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Patterns unlock as you check in'), findsOneWidget);
    });

    testWidgets('renders chart, weekly insights, tags, and correlations with data', (
      tester,
    ) async {
      await controller.saveCheckIn(
        date: DateTime(2026, 11, 23),
        mood: 2,
        tags: ['Work'],
      );
      await controller.saveCheckIn(
        date: DateTime(2026, 11, 24),
        mood: 5,
        tags: ['Exercise'],
      );
      await controller.saveCheckIn(
        date: DateTime(2026, 11, 25),
        mood: 5,
        tags: ['Exercise', 'Friends'],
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
        find.text('Mood trend'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Mood trend'), findsOneWidget);
      await tester.ensureVisible(find.text('30d'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('30d'));
      await tester.pump();

      await tester.scrollUntilVisible(
        find.text('Weekly & 30-day insights'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Weekly & 30-day insights'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Mood by day of week'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Mood by day of week'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Mood distribution'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Mood distribution'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Most common tags'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Most common tags'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Tag mood correlations'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Tag mood correlations'), findsOneWidget);
    });
  });
}
