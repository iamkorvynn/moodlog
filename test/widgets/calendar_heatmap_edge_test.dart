import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/widgets/calendar_heatmap.dart';

void main() {
  group('CalendarHeatmap edge cases', () {
    testWidgets('renders 29 days for leap February 2024', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CalendarHeatmap(
                month: DateTime(2024, 2, 1),
                entries: const [],
                settings: AppSettings(),
                today: DateTime(2026, 11, 25),
                onMonthChanged: (_) {},
                onDaySelected: (_) {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('February 2024'), findsOneWidget);
      expect(find.byKey(const ValueKey('calendar-day-2024-02-29')), findsOneWidget);
    });

    testWidgets('renders 28 days for non-leap February 2026', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CalendarHeatmap(
                month: DateTime(2026, 2, 1),
                entries: const [],
                settings: AppSettings(),
                today: DateTime(2026, 11, 25),
                onMonthChanged: (_) {},
                onDaySelected: (_) {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('February 2026'), findsOneWidget);
      expect(find.byKey(const ValueKey('calendar-day-2026-02-28')), findsOneWidget);
      expect(find.byKey(const ValueKey('calendar-day-2026-02-29')), findsNothing);
    });

    testWidgets('disables next-month button on current month and enables on past month', (
      tester,
    ) async {
      var month = DateTime(2026, 11, 1);
      final today = DateTime(2026, 11, 25);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, setState) {
                  return CalendarHeatmap(
                    month: month,
                    entries: [
                      MoodEntry(
                        dateKey: '2026-10-15',
                        mood: 4,
                        createdAt: today,
                        updatedAt: today,
                      ),
                    ],
                    settings: AppSettings(),
                    today: today,
                    onMonthChanged: (m) => setState(() => month = m),
                    onDaySelected: (_) {},
                  );
                },
              ),
            ),
          ),
        ),
      );

      final nextBtnDisabled = tester.widget<IconButton>(
        find.byKey(const ValueKey('calendar-next-month')),
      );
      expect(nextBtnDisabled.onPressed, isNull);

      await tester.tap(find.byKey(const ValueKey('calendar-prev-month')));
      await tester.pump();
      expect(find.text('October 2026'), findsOneWidget);

      final nextBtnEnabled = tester.widget<IconButton>(
        find.byKey(const ValueKey('calendar-next-month')),
      );
      expect(nextBtnEnabled.onPressed, isNotNull);

      await tester.tap(find.byKey(const ValueKey('calendar-next-month')));
      await tester.pump();
      expect(find.text('November 2026'), findsOneWidget);
    });

    testWidgets('navigates backwards across year boundary Jan 2026 to Dec 2025', (
      tester,
    ) async {
      var month = DateTime(2026, 1, 1);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, setState) {
                  return CalendarHeatmap(
                    month: month,
                    entries: const [],
                    settings: AppSettings(),
                    today: DateTime(2026, 11, 25),
                    onMonthChanged: (m) => setState(() => month = m),
                    onDaySelected: (_) {},
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('calendar-prev-month')));
      await tester.pump();
      expect(find.text('December 2025'), findsOneWidget);
    });
  });
}
