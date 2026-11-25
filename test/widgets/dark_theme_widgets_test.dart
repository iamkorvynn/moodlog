import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/models/mood_level.dart';
import 'package:moodlog/models/mood_stats.dart';
import 'package:moodlog/models/mood_tag.dart';
import 'package:moodlog/theme/app_theme.dart';
import 'package:moodlog/widgets/calendar_heatmap.dart';
import 'package:moodlog/widgets/correlation_tile.dart';
import 'package:moodlog/widgets/empty_state_card.dart';
import 'package:moodlog/widgets/entry_card.dart';
import 'package:moodlog/widgets/mood_badge.dart';
import 'package:moodlog/widgets/mood_distribution_card.dart';
import 'package:moodlog/widgets/mood_line_chart.dart';
import 'package:moodlog/widgets/mood_selector.dart';
import 'package:moodlog/widgets/streak_banner.dart';
import 'package:moodlog/widgets/tag_chip_selector.dart';
import 'package:moodlog/widgets/weekday_breakdown_card.dart';

void main() {
  final ts = DateTime(2026, 11, 25, 20, 0);
  final entry = MoodEntry(
    dateKey: '2026-11-25',
    mood: 4,
    note: 'Evening reflection',
    tags: const ['Sleep', 'Health'],
    createdAt: ts,
    updatedAt: ts,
  );
  final settings = AppSettings();

  Widget wrapDark(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  group('Dark theme widget rendering', () {
    testWidgets('MoodBadge renders all 5 mood levels in dark theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapDark(
          Wrap(
            children: MoodLevel.values
                .map((l) => MoodBadge(moodScore: l.score, settings: settings))
                .toList(),
          ),
        ),
      );
      for (final l in MoodLevel.values) {
        expect(find.text(l.defaultLabel), findsOneWidget);
      }
    });

    testWidgets('MoodSelector and TagChipSelector render cleanly in dark theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapDark(
          Column(
            children: [
              MoodSelector(
                selectedMood: 4,
                onSelect: (_) {},
                settings: settings,
              ),
              TagChipSelector(
                availableTags: MoodTag.defaults(),
                selectedTags: const ['Work'],
                onToggleTag: (_) {},
              ),
            ],
          ),
        ),
      );
      expect(find.text('Good'), findsOneWidget);
      expect(find.text('Work'), findsOneWidget);
    });

    testWidgets('EntryCard supports optional copy button and hides when null', (
      tester,
    ) async {
      var copied = false;
      await tester.pumpWidget(
        wrapDark(
          Column(
            children: [
              EntryCard(
                entry: entry,
                settings: settings,
                now: ts,
                onCopyTap: () => copied = true,
              ),
              EntryCard(
                entry: entry.copyWith(dateKey: '2026-11-24', note: ''),
                settings: settings,
                now: ts,
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('copy-entry-2026-11-25')));
      await tester.pump();
      expect(copied, isTrue);
      expect(find.text('Yesterday'), findsOneWidget);
    });

    testWidgets('Analytics widgets render cleanly in dark theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapDark(
          Column(
            children: [
              const StreakBanner(
                streakInfo: StreakInfo(
                  currentStreak: 3,
                  longestStreak: 7,
                  totalEntries: 10,
                  checkedInToday: true,
                ),
                average7Days: 4.1,
              ),
              CalendarHeatmap(
                month: DateTime(2026, 11, 1),
                entries: [entry],
                settings: settings,
                today: ts,
                onMonthChanged: (_) {},
                onDaySelected: (_) {},
              ),
              MoodLineChart(
                points: [
                  DailyMoodPoint(dateKey: '2026-11-24', date: ts, mood: 3),
                  DailyMoodPoint(dateKey: '2026-11-25', date: ts, mood: 4),
                ],
              ),
              const CorrelationTile(
                correlation: TagCorrelation(
                  tag: 'Sleep',
                  withTagAverage: 4.5,
                  withoutTagAverage: 3.5,
                  delta: 1.0,
                  withTagCount: 3,
                  withoutTagCount: 3,
                ),
              ),
              const WeekdayBreakdownCard(
                weekdays: [WeekdayAverage(weekday: 3, average: 4.0, count: 1)],
              ),
              MoodDistributionCard(entries: [entry], settings: settings),
              const EmptyStateCard(
                icon: Icons.mood,
                title: 'Empty',
                message: 'Nothing yet',
              ),
            ],
          ),
        ),
      );
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('Mood distribution'), findsOneWidget);
    });
  });
}
