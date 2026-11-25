import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_level.dart';
import 'package:moodlog/models/mood_stats.dart';
import 'package:moodlog/widgets/correlation_tile.dart';
import 'package:moodlog/widgets/mood_badge.dart';
import 'package:moodlog/widgets/mood_selector.dart';
import 'package:moodlog/widgets/streak_banner.dart';

void main() {
  group('Mood widget accessibility semantics', () {
    testWidgets('MoodBadge exposes Mood semantic label for each score', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final settings = AppSettings();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: MoodLevel.values
                  .map((l) => MoodBadge(moodScore: l.score, settings: settings))
                  .toList(),
            ),
          ),
        ),
      );

      for (final level in MoodLevel.values) {
        expect(
          find.bySemanticsLabel('Mood: ${level.defaultLabel}'),
          findsOneWidget,
        );
      }
      handle.dispose();
    });

    testWidgets('MoodSelector exposes numbered Mood semantic labels', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final settings = AppSettings(moodLabels: {5: 'Radiant'});
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoodSelector(
              selectedMood: 5,
              onSelect: (_) {},
              settings: settings,
            ),
          ),
        ),
      );

      expect(find.bySemanticsLabel('Mood 1: Awful'), findsOneWidget);
      expect(find.bySemanticsLabel('Mood 5: Radiant'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('StreakBanner and CorrelationTile expose semantic summaries', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                StreakBanner(
                  streakInfo: StreakInfo(
                    currentStreak: 4,
                    longestStreak: 9,
                    totalEntries: 12,
                    checkedInToday: true,
                  ),
                ),
                CorrelationTile(
                  correlation: TagCorrelation(
                    tag: 'Sleep',
                    withTagAverage: 4.5,
                    withoutTagAverage: 3.2,
                    delta: 1.3,
                    withTagCount: 4,
                    withoutTagCount: 4,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        find.bySemanticsLabel('Current streak 4 days, longest streak 9 days'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Sleep mood difference +1.30'),
        findsOneWidget,
      );
      handle.dispose();
    });
  });
}
