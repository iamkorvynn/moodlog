import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/widgets/mood_distribution_card.dart';

void main() {
  group('MoodDistributionCard', () {
    testWidgets('shows counts for each mood level from 5 down to 1', (
      tester,
    ) async {
      final ts = DateTime(2026, 11, 25);
      final entries = [
        MoodEntry(dateKey: '2026-11-23', mood: 5, createdAt: ts, updatedAt: ts),
        MoodEntry(dateKey: '2026-11-24', mood: 5, createdAt: ts, updatedAt: ts),
        MoodEntry(dateKey: '2026-11-25', mood: 3, createdAt: ts, updatedAt: ts),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoodDistributionCard(
              entries: entries,
              settings: AppSettings(),
            ),
          ),
        ),
      );

      expect(find.text('Mood distribution'), findsOneWidget);
      expect(find.text('Great'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('0'), findsNWidgets(3));
    });
  });
}
