import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_level.dart';
import 'package:moodlog/widgets/mood_badge.dart';

void main() {
  group('MoodBadge', () {
    testWidgets('renders default mood label and icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoodBadge(moodScore: 4, settings: AppSettings()),
          ),
        ),
      );

      expect(find.text('Good'), findsOneWidget);
      expect(find.byIcon(MoodLevel.good.icon), findsOneWidget);
    });

    testWidgets('renders custom mood label from settings', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoodBadge(
              moodScore: 5,
              settings: AppSettings(moodLabels: {5: 'Joyful'}),
              compact: true,
            ),
          ),
        ),
      );

      expect(find.text('Joyful'), findsOneWidget);
      expect(find.byIcon(MoodLevel.great.icon), findsOneWidget);
    });
  });
}
