import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/mood_stats.dart';
import 'package:moodlog/widgets/streak_banner.dart';

void main() {
  group('StreakBanner', () {
    testWidgets('shows zero streaks and dash when empty', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StreakBanner(streakInfo: StreakInfo.empty),
          ),
        ),
      );

      expect(find.text('Current streak'), findsOneWidget);
      expect(find.text('Longest ever'), findsOneWidget);
      expect(find.text('7-day avg'), findsOneWidget);
      expect(find.text('—', findRichText: true), findsOneWidget);
    });

    testWidgets('formats singular/plural days and average mood', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StreakBanner(
              streakInfo: StreakInfo(
                currentStreak: 1,
                longestStreak: 6,
                totalEntries: 10,
                checkedInToday: true,
              ),
              average7Days: 4.25,
            ),
          ),
        ),
      );

      expect(find.text('1 day', findRichText: true), findsOneWidget);
      expect(find.text('6 days', findRichText: true), findsOneWidget);
      expect(find.text('4.3 / 5', findRichText: true), findsOneWidget);
    });
  });
}
