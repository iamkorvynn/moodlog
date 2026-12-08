import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/mood_entry.dart';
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

  group('JournalScreen', () {
    testWidgets('shows empty state when no entries exist', (tester) async {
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

      expect(find.text('No journal entries yet'), findsOneWidget);
    });

    testWidgets('searches by note text and filters by mood', (tester) async {
      await controller.saveCheckIn(
        date: DateTime(2026, 11, 24),
        mood: 2,
        note: 'Rainy traffic commute',
        tags: ['Work'],
      );
      await controller.saveCheckIn(
        date: DateTime(2026, 11, 25),
        mood: 5,
        note: 'Sunny trail hike',
        tags: ['Exercise'],
      );

      MoodEntry? tapped;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: JournalScreen(
              controller: controller,
              onEntryTap: (e) => tapped = e,
              onNewCheckInTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Rainy traffic commute'), findsOneWidget);
      expect(find.text('Sunny trail hike'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('journal-search-field')),
        'hike',
      );
      await tester.pump();
      expect(find.text('Sunny trail hike'), findsOneWidget);
      expect(find.text('Rainy traffic commute'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('journal-clear-search')));
      await tester.pump();
      expect(find.text('Rainy traffic commute'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('journal-filter-2')));
      await tester.pump();
      expect(find.text('Rainy traffic commute'), findsOneWidget);
      expect(find.text('Sunny trail hike'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('journal-entry-2026-11-24')));
      await tester.pump();
      expect(tapped?.dateKey, '2026-11-24');
    });

    testWidgets('groups journal entries under month headers', (tester) async {
      await controller.saveCheckIn(
        date: DateTime(2026, 10, 30),
        mood: 3,
        note: 'October reflection',
      );
      await controller.saveCheckIn(
        date: DateTime(2026, 11, 25),
        mood: 5,
        note: 'November highlight',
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

      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('October 2026'), findsOneWidget);
      expect(find.text('1 entry'), findsNWidgets(2));
    });
  });
}
