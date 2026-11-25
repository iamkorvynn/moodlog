import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/main.dart';
import 'package:moodlog/screens/dashboard_screen.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  group('DashboardScreen greeting and quick mood shortcuts', () {
    testWidgets('shows morning, afternoon, and evening greetings by clock hour', (
      tester,
    ) async {
      for (final item in [
        (hour: 8, text: 'Good morning'),
        (hour: 14, text: 'Good afternoon'),
        (hour: 20, text: 'Good evening'),
      ]) {
        final controller = MoodController(
          repository: InMemoryMoodRepository(),
          notificationService: NoopNotificationService(),
          clock: () => DateTime(2026, 11, 25, item.hour, 0),
        );
        await controller.load();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: DashboardScreen(
                controller: controller,
                onCheckInTap: () {},
                onEditEntryTap: (_) {},
                onViewAllJournal: () {},
              ),
            ),
          ),
        );

        expect(find.textContaining(item.text), findsOneWidget);
      }
    });

    testWidgets('displays weekly check-in progress pill count accurately', (
      tester,
    ) async {
      final now = DateTime(2026, 11, 25, 20, 0);
      final controller = MoodController(
        repository: InMemoryMoodRepository(),
        notificationService: NoopNotificationService(),
        clock: () => now,
      );
      await controller.load();
      await controller.saveCheckIn(date: DateTime(2026, 11, 23), mood: 4);
      await controller.saveCheckIn(date: DateTime(2026, 11, 25), mood: 5);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DashboardScreen(
              controller: controller,
              onCheckInTap: () {},
              onEditEntryTap: (_) {},
              onViewAllJournal: () {},
            ),
          ),
        ),
      );

      expect(find.text('2/7 this week'), findsOneWidget);
    });

    testWidgets('tapping quick mood shortcut opens CheckInScreen with mood preselected', (
      tester,
    ) async {
      final controller = MoodController(
        repository: InMemoryMoodRepository(),
        notificationService: NoopNotificationService(),
        clock: () => DateTime(2026, 11, 25, 19, 0),
      );
      await controller.load();

      await tester.pumpWidget(MoodLogApp(controller: controller));
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('quick-mood-4')));
      await tester.pumpAndSettle();

      expect(find.text('Daily Check-In'), findsOneWidget);
      expect(find.textContaining('Good —'), findsOneWidget);
    });
  });
}
