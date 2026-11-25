import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/mood_stats.dart';
import 'package:moodlog/widgets/mood_line_chart.dart';

void main() {
  group('MoodLineChart', () {
    testWidgets('shows helpful prompt when no points have entries', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoodLineChart(
              points: [
                DailyMoodPoint(
                  dateKey: '2026-11-24',
                  date: DateTime(2026, 11, 24),
                ),
                DailyMoodPoint(
                  dateKey: '2026-11-25',
                  date: DateTime(2026, 11, 25),
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        find.text(
          'Check in on at least one day in this window to plot your trend.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('renders CustomPaint and axis labels when points exist', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoodLineChart(
              points: [
                DailyMoodPoint(
                  dateKey: '2026-11-23',
                  date: DateTime(2026, 11, 23),
                  mood: 2,
                ),
                DailyMoodPoint(
                  dateKey: '2026-11-24',
                  date: DateTime(2026, 11, 24),
                  mood: 4,
                ),
                DailyMoodPoint(
                  dateKey: '2026-11-25',
                  date: DateTime(2026, 11, 25),
                  mood: 5,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(CustomPaint), findsWidgets);
      expect(find.text('Nov 23'), findsOneWidget);
      expect(find.text('Nov 25'), findsOneWidget);
    });
  });
}
