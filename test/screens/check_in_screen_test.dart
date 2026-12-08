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

  group('CheckInScreen', () {
    testWidgets('validates mood selection before saving', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: CheckInScreen(controller: controller)),
      );
      await tester.pump();

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('save-checkin-button')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('save-checkin-button')));
      await tester.pump();

      expect(find.byKey(const ValueKey('mood-validation-error')), findsOneWidget);
      expect(controller.entries, isEmpty);
    });

    testWidgets('saves new check-in with mood, note, and tags', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CheckInScreen(controller: controller),
                    ),
                  );
                },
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
      await tester.enterText(
        find.byKey(const ValueKey('journal-note-field')),
        'Calm afternoon with tea.',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('tag-chip-Sleep')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('tag-chip-Sleep')));
      await tester.pump();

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

      expect(controller.entries.length, 1);
      expect(controller.todayEntry?.mood, 4);
      expect(controller.todayEntry?.note, 'Calm afternoon with tea.');
      expect(controller.todayEntry?.tags, ['Sleep']);
    });

    testWidgets('edits and deletes an existing check-in', (tester) async {
      await controller.saveCheckIn(
        date: now,
        mood: 3,
        note: 'Initial note',
        tags: ['Work'],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CheckInScreen(controller: controller),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Check-In'), findsOneWidget);
      expect(find.text('Initial note'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('delete-entry-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-delete-entry')));
      await tester.pumpAndSettle();

      expect(controller.entries, isEmpty);
    });
  });
}
