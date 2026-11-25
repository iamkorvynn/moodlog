import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_level.dart';
import 'package:moodlog/widgets/mood_badge.dart';
import 'package:moodlog/widgets/mood_selector.dart';

void main() {
  group('MoodBadge & MoodSelector all-level matrix', () {
    for (final level in MoodLevel.values) {
      testWidgets('MoodBadge displays level ${level.score} (${level.defaultLabel})', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: MoodBadge(moodScore: level.score, settings: AppSettings()),
            ),
          ),
        );
        expect(find.text(level.defaultLabel), findsOneWidget);
        expect(find.byIcon(level.icon), findsOneWidget);
      });

      testWidgets('MoodSelector selects level ${level.score} on tap', (
        tester,
      ) async {
        int? picked;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: MoodSelector(
                selectedMood: null,
                settings: AppSettings(),
                onSelect: (s) => picked = s,
              ),
            ),
          ),
        );
        await tester.tap(find.byKey(ValueKey('mood-option-${level.score}')));
        await tester.pump();
        expect(picked, level.score);
      });
    }
  });
}
