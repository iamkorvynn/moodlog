import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/screens/journal_screen.dart';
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

  group('JournalScreen tag filtering and copy', () {
    testWidgets('filters by tag, shows result count, and resets filters', (
      tester,
    ) async {
      await controller.saveCheckIn(
        date: DateTime(2026, 11, 23),
        mood: 3,
        note: 'Busy sprint',
        tags: ['Work'],
      );
      await controller.saveCheckIn(
        date: DateTime(2026, 11, 24),
        mood: 5,
        note: 'Morning yoga',
        tags: ['Exercise', 'Health'],
      );
      await controller.saveCheckIn(
        date: DateTime(2026, 11, 25),
        mood: 4,
        note: 'Dinner with family',
        tags: ['Family'],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: JournalScreen(
              controller: controller,
              onEntryTap: (_) {},
              onNewCheckInTap: () {},
            ),
          ),
        ),
      );

      expect(
        tester.widget<Text>(find.byKey(const ValueKey('journal-result-count'))).data,
        '3 entries',
      );
      expect(find.text('November 2026'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('journal-tag-filter-Exercise')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('journal-tag-filter-Exercise')));
      await tester.pump();
      expect(find.text('Showing 1 of 3 entries'), findsOneWidget);
      expect(find.text('Morning yoga'), findsOneWidget);
      expect(find.text('Busy sprint'), findsNothing);

      // Combine with conflicting mood filter => empty search results card
      await tester.tap(find.byKey(const ValueKey('journal-filter-1')));
      await tester.pump();
      expect(find.text('No matching entries'), findsOneWidget);

      await tester.tap(find.text('Clear filters'));
      await tester.pump();
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('journal-result-count'))).data,
        '3 entries',
      );
    });

    testWidgets('copies entry plain text with snackbar confirmation', (
      tester,
    ) async {
      String? copiedText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copiedText = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      await controller.saveCheckIn(
        date: now,
        mood: 5,
        note: 'Quiet sunset walk.',
        tags: ['Health'],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: JournalScreen(
              controller: controller,
              onEntryTap: (_) {},
              onNewCheckInTap: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('copy-entry-2026-11-25')));
      await tester.pump();
      await tester.pump();
      expect(copiedText, contains('2026-11-25 — Great (5/5)'));
      expect(copiedText, contains('Quiet sunset walk.'));
      expect(find.text('Journal entry copied to clipboard.'), findsOneWidget);
    });
  });
}
