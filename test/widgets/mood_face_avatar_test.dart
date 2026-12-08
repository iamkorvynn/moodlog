import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/mood_level.dart';
import 'package:moodlog/theme/app_theme.dart';
import 'package:moodlog/widgets/mood_face_avatar.dart';

void main() {
  group('MoodFaceAvatar', () {
    testWidgets('renders expressive icon for each mood level in light and dark', (
      tester,
    ) async {
      for (final brightness in [Brightness.light, Brightness.dark]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: brightness == Brightness.light
                ? AppTheme.light()
                : AppTheme.dark(),
            home: Scaffold(
              body: Row(
                children: MoodLevel.values
                    .map(
                      (level) => MoodFaceAvatar(
                        level: level,
                        size: 38,
                        showHalo: level.score.isOdd,
                        selected: level.score >= 3,
                      ),
                    )
                    .toList(growable: false),
              ),
            ),
          ),
        );

        for (final level in MoodLevel.values) {
          expect(find.byIcon(level.icon), findsOneWidget);
        }
      }
    });
  });
}
