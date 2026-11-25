import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/mood_stats.dart';
import 'package:moodlog/widgets/mood_line_chart.dart';

void main() {
  group('MoodLineChart edge cases', () {
    testWidgets('handles empty points list with empty prompt', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: MoodLineChart(points: [])),
        ),
      );
      expect(
        find.text(
          'Check in on at least one day in this window to plot your trend.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('renders single logged point without crashing', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoodLineChart(
              points: [
                DailyMoodPoint(
                  dateKey: '2026-11-25',
                  date: DateTime(2026, 11, 25),
                  mood: 4,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsWidgets);
      expect(find.text('Nov 25'), findsNWidgets(2));
    });

    testWidgets('renders 30-day sparse series with all 5 mood levels', (
      tester,
    ) async {
      final start = DateTime(2026, 10, 27);
      final points = List.generate(30, (i) {
        final d = start.add(Duration(days: i));
        final key =
            '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
        return DailyMoodPoint(
          dateKey: key,
          date: d,
          mood: i % 5 == 0 ? (i ~/ 5) % 5 + 1 : null,
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: MoodLineChart(points: points)),
        ),
      );
      expect(find.text('Oct 27'), findsOneWidget);
      expect(find.text('Nov 25'), findsOneWidget);
    });
  });
}
