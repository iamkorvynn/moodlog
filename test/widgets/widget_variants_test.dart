import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/models/mood_stats.dart';
import 'package:moodlog/widgets/correlation_tile.dart';
import 'package:moodlog/widgets/empty_state_card.dart';
import 'package:moodlog/widgets/entry_card.dart';
import 'package:moodlog/widgets/mood_distribution_card.dart';
import 'package:moodlog/widgets/weekday_breakdown_card.dart';

void main() {
  group('Widget empty and neutral variants', () {
    testWidgets('WeekdayBreakdownCard shows dashes for all 7 days when empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: WeekdayBreakdownCard(weekdays: [])),
        ),
      );
      expect(find.text('—'), findsNWidgets(7));
    });

    testWidgets('MoodDistributionCard shows 0 across all 5 levels when empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoodDistributionCard(entries: const [], settings: AppSettings()),
          ),
        ),
      );
      expect(find.text('0'), findsNWidgets(5));
    });

    testWidgets('CorrelationTile formats near-zero neutral delta cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CorrelationTile(
              correlation: TagCorrelation(
                tag: 'Commute',
                withTagAverage: 3.5,
                withoutTagAverage: 3.5,
                delta: 0.0,
                withTagCount: 3,
                withoutTagCount: 3,
              ),
            ),
          ),
        ),
      );
      expect(find.text('+0.00'), findsOneWidget);
    });

    testWidgets('EmptyStateCard renders cleanly without action button', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyStateCard(
              icon: Icons.info_outline,
              title: 'Nothing here',
              message: 'Check back later.',
            ),
          ),
        ),
      );
      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('EntryCard formats older historical date without Today/Yesterday subtitle', (
      tester,
    ) async {
      final now = DateTime(2026, 11, 25);
      final entry = MoodEntry(
        dateKey: '2026-11-10',
        mood: 3,
        createdAt: now,
        updatedAt: now,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EntryCard(entry: entry, settings: AppSettings(), now: now),
          ),
        ),
      );
      expect(find.text('Tue, Nov 10, 2026'), findsOneWidget);
    });
  });
}
