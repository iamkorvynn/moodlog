import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/screens/check_in_screen.dart';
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

  group('CheckInScreen edge cases', () {
    testWidgets('preselects initialMood and shows mood description caption', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: CheckInScreen(controller: controller, initialMood: 5),
        ),
      );
      await tester.pump();

      expect(
        find.byKey(const ValueKey('selected-mood-description')),
        findsOneWidget,
      );
      expect(find.textContaining('Great —'), findsOneWidget);
    });

    testWidgets('shows past-date banner when opened for a previous day', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: CheckInScreen(
            controller: controller,
            initialDate: DateTime(2026, 11, 20),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const ValueKey('past-date-banner')), findsOneWidget);
      expect(find.text('Logging a check-in for a past day'), findsOneWidget);
    });

    testWidgets('canceling delete keeps existing entry untouched', (
      tester,
    ) async {
      await controller.saveCheckIn(date: now, mood: 4, note: 'Keep me');

      await tester.pumpWidget(
        MaterialApp(home: CheckInScreen(controller: controller)),
      );
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('delete-entry-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(controller.entries.length, 1);
      expect(controller.todayEntry?.note, 'Keep me');
    });

    testWidgets('adding custom tag inline persists tag and includes it on save', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CheckInScreen(controller: controller),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('mood-option-4')));
      await tester.pump();

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('add-custom-tag-button')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('add-custom-tag-button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-custom-tag-button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('custom-tag-input')),
        'Journaling',
      );
      await tester.tap(find.byKey(const ValueKey('confirm-add-tag')));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('save-checkin-button')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('save-checkin-button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('save-checkin-button')));
      await tester.pumpAndSettle();

      expect(controller.tags.any((t) => t.name == 'Journaling'), isTrue);
      expect(controller.todayEntry?.tags, contains('Journaling'));
    });
  });
}
