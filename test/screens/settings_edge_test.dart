import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/mood_level.dart';
import 'package:moodlog/screens/settings_screen.dart';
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

  group('SettingsScreen edge cases', () {
    testWidgets('adds and deletes a custom tag and resets mood labels', (
      tester,
    ) async {
      await controller.updateMoodLabel(1, 'Rough');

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
        find.byKey(const ValueKey('reset-mood-labels-button')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('reset-mood-labels-button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('reset-mood-labels-button')));
      await tester.pump();
      expect(controller.settings.labelFor(MoodLevel.awful), 'Awful');

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('settings-add-tag-button')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('settings-add-tag-button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-add-tag-button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('settings-custom-tag-input')),
        'Music',
      );
      await tester.tap(find.byKey(const ValueKey('settings-confirm-add-tag')));
      await tester.pumpAndSettle();
      expect(controller.tags.any((t) => t.name == 'Music'), isTrue);

      final chipFinder = find.byKey(const ValueKey('custom-tag-chip-Music'));
      await tester.scrollUntilVisible(
        chipFinder,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(chipFinder);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: chipFinder,
          matching: find.byIcon(Icons.close_rounded),
        ),
      );
      await tester.pump();
      expect(controller.tags.any((t) => t.name == 'Music'), isFalse);
    });

    testWidgets('opens plain-text export dialog and shows privacy card', (
      tester,
    ) async {
      await controller.saveCheckIn(
        date: now,
        mood: 5,
        note: 'Great music practice',
      );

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
        find.byKey(const ValueKey('export-text-tile')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('export-text-tile')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('export-text-tile')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('export-text-preview')), findsOneWidget);
      expect(find.textContaining('Great music practice'), findsWidgets);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('about-privacy-card')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('MoodLog • 100% Local-Only'), findsOneWidget);
    });

    testWidgets('canceling clear-all-data preserves existing entries', (
      tester,
    ) async {
      await controller.saveCheckIn(date: now, mood: 4, note: 'Keep intact');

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
        find.byKey(const ValueKey('clear-all-data-tile')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('clear-all-data-tile')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('clear-all-data-tile')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(controller.entries.length, 1);
    });
  });
}
