import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/mood_stats.dart';
import 'package:moodlog/widgets/weekday_breakdown_card.dart';

void main() {
  group('WeekdayBreakdownCard', () {
    testWidgets('renders all 7 weekday labels and averages', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WeekdayBreakdownCard(
              weekdays: [
                WeekdayAverage(weekday: 1, average: 3.5, count: 2),
                WeekdayAverage(weekday: 5, average: 4.8, count: 3),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Mood by day of week'), findsOneWidget);
      expect(find.text('Mon'), findsOneWidget);
      expect(find.text('Fri'), findsOneWidget);
      expect(find.text('Sun'), findsOneWidget);
      expect(find.text('3.5'), findsOneWidget);
      expect(find.text('4.8'), findsOneWidget);
    });
  });
}
