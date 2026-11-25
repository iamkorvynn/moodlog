import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_level.dart';
import 'package:moodlog/screens/settings_screen.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  late MoodController controller;
  late NoopNotificationService notifications;
  final now = DateTime(2026, 11, 25, 20, 0);

  setUp(() async {
    notifications = NoopNotificationService();
    controller = MoodController(
      repository: InMemoryMoodRepository(),
      notificationService: notifications,
      clock: () => now,
    );
    await controller.load();
  });

  group('SettingsScreen', () {
    testWidgets('toggles reminder, triggers test notification, and switches theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnimatedBuilder(
              animation: controller,
              builder: (context, _) => SettingsScreen(controller: controller),
            ),
          ),
        ),
      );

      expect(find.text('9:00 PM'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('reminder-toggle')));
      await tester.pump();
      expect(controller.settings.reminderEnabled, isFalse);
      expect(notifications.cancelCount, 1);

      await tester.tap(find.byKey(const ValueKey('test-reminder-tile')));
      await tester.pump();
      expect(notifications.testNotificationCount, 1);

      await tester.tap(find.text('Dark'));
      await tester.pump();
      expect(controller.settings.themePreference, AppThemePreference.dark);
    });

    testWidgets('edits mood label, exports JSON, and clears all data', (
      tester,
    ) async {
      await controller.saveCheckIn(date: now, mood: 4, note: 'Good day');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnimatedBuilder(
              animation: controller,
              builder: (context, _) => SettingsScreen(controller: controller),
            ),
          ),
        ),
      );

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('mood-label-tile-5')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('mood-label-tile-5')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('mood-label-tile-5')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('mood-label-input-5')),
        'Thriving',
      );
      await tester.tap(find.byKey(const ValueKey('confirm-mood-label')));
      await tester.pumpAndSettle();
      expect(controller.settings.labelFor(MoodLevel.great), 'Thriving');

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('export-data-tile')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('export-data-tile')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('export-data-tile')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('export-json-preview')), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('clear-all-data-tile')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('clear-all-data-tile')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('clear-all-data-tile')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-clear-all-data')));
      await tester.pumpAndSettle();

      expect(controller.entries, isEmpty);
    });
  });
}
