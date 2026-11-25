import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/widgets/calendar_heatmap.dart';

void main() {
  group('CalendarHeatmap', () {
    testWidgets('renders month header, day cells, and handles month/day taps', (
      tester,
    ) async {
      var activeMonth = DateTime(2026, 11, 1);
      DateTime? tappedDay;
      final today = DateTime(2026, 11, 25);
      final entries = [
        MoodEntry(
          dateKey: '2026-11-24',
          mood: 5,
          createdAt: today,
          updatedAt: today,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, setState) {
                  return CalendarHeatmap(
                    month: activeMonth,
                    entries: entries,
                    settings: AppSettings(),
                    today: today,
                    onMonthChanged: (m) => setState(() => activeMonth = m),
                    onDaySelected: (d) => tappedDay = d,
                  );
                },
              ),
            ),
          ),
        ),
      );

      expect(find.text('November 2026'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('calendar-day-2026-11-24')));
      await tester.pump();
      expect(tappedDay, DateTime(2026, 11, 24));

      // Future day cannot be tapped
      await tester.tap(find.byKey(const ValueKey('calendar-day-2026-11-28')));
      await tester.pump();
      expect(tappedDay, DateTime(2026, 11, 24));

      await tester.tap(find.byKey(const ValueKey('calendar-prev-month')));
      await tester.pump();
      expect(find.text('October 2026'), findsOneWidget);
    });
  });
}
