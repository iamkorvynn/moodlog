import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/screens/dashboard_screen.dart';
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

  group('DashboardScreen', () {
    testWidgets('shows empty state and Check in now button when empty', (
      tester,
    ) async {
      var checkInTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DashboardScreen(
              controller: controller,
              onCheckInTap: () => checkInTapped = true,
              onEditEntryTap: (_) {},
              onViewAllJournal: () {},
            ),
          ),
        ),
      );

      expect(find.text('Not checked in yet'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Your mood log starts here'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Your mood log starts here'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('dashboard-checkin-now')));
      await tester.pump();
      expect(checkInTapped, isTrue);
    });

    testWidgets('shows today check-in summary and recent entries when logged', (
      tester,
    ) async {
      await controller.saveCheckIn(
        date: now,
        mood: 5,
        note: 'Wonderful morning walk.',
        tags: ['Exercise'],
      );

      var edited = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DashboardScreen(
              controller: controller,
              onCheckInTap: () {},
              onEditEntryTap: (_) => edited = true,
              onViewAllJournal: () {},
            ),
          ),
        ),
      );

      expect(find.text('Today is checked in'), findsOneWidget);
      expect(find.text('Checked in today'), findsOneWidget);
      expect(find.byKey(const ValueKey('dashboard-week-strip')), findsOneWidget);
      expect(find.text('Wonderful morning walk.'), findsWidgets);

      await tester.tap(find.byKey(const ValueKey('dashboard-edit-today')));
      await tester.pump();
      expect(edited, isTrue);
    });
  });
}
