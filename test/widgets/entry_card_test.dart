import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/widgets/entry_card.dart';

void main() {
  group('EntryCard', () {
    testWidgets('shows relative day, mood badge, note, and tags', (
      tester,
    ) async {
      var tapped = false;
      final now = DateTime(2026, 11, 25, 20, 0);
      final entry = MoodEntry(
        dateKey: '2026-11-25',
        mood: 4,
        note: 'Walked along the river and slept well.',
        tags: const ['Exercise', 'Sleep'],
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EntryCard(
              entry: entry,
              settings: AppSettings(),
              now: now,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Good'), findsOneWidget);
      expect(
        find.text('Walked along the river and slept well.'),
        findsOneWidget,
      );
      expect(find.text('Exercise'), findsOneWidget);
      expect(find.text('Sleep'), findsOneWidget);

      await tester.tap(find.byType(EntryCard));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });
}
