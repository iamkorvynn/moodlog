import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_level.dart';
import 'package:moodlog/widgets/mood_badge.dart';
import 'package:moodlog/widgets/mood_selector.dart';

void main() {
  group('Mood widget accessibility semantics', () {
    testWidgets('MoodBadge exposes Mood semantic label for each score', (
      tester,
    ) async {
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
    });

    testWidgets('MoodSelector exposes numbered Mood semantic labels', (
      tester,
    ) async {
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
    });
  });
}
