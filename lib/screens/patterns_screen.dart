import 'package:material_ui/material_ui.dart';

import '../models/mood_level.dart';
import '../models/mood_stats.dart';
import '../state/mood_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../utils/mood_insights_helper.dart';
import '../utils/stats_calculator.dart';
import '../widgets/calendar_heatmap.dart';
import '../widgets/correlation_tile.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/mood_distribution_card.dart';
import '../widgets/mood_face_avatar.dart';
import '../widgets/mood_line_chart.dart';
import '../widgets/streak_banner.dart';
import '../widgets/weekday_breakdown_card.dart';

/// Weekly and monthly mood patterns, calendar heatmap, trends, and tag correlations.
class PatternsScreen extends StatefulWidget {
  const PatternsScreen({
    super.key,
    required this.controller,
    required this.onDaySelected,
  });

  final MoodController controller;
  final ValueChanged<DateTime> onDaySelected;

  @override
  State<PatternsScreen> createState() => _PatternsScreenState();
}

class _PatternsScreenState extends State<PatternsScreen> {
  late DateTime _calendarMonth;
  int _chartDays = 7;

  @override
  void initState() {
    super.initState();
    _calendarMonth = MoodDateUtils.startOfMonth(widget.controller.now);
  }

  String _trendLabel(TrendDirection direction) {
    switch (direction) {
      case TrendDirection.improving:
        return 'Improving';
      case TrendDirection.steady:
        return 'Steady';
      case TrendDirection.declining:
        return 'Dipping';
      case TrendDirection.insufficientData:
        return 'Need more days';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final controller = widget.controller;
    final streaks = controller.streakInfo;
    final trends = controller.trendStats;
    final series = controller.moodSeries(_chartDays);
    final frequencies = controller.tagFrequencies;
    final correlations = controller.tagCorrelations;
    final monthly = StatsCalculator.monthlySummary(
      controller.entries,
      year: _calendarMonth.year,
      month: _calendarMonth.month,
    );

    final showBestWorstCards =
        trends.bestWeekday != null || trends.worstWeekday != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
      children: [
        StreakBanner(
          streakInfo: streaks,
          average7Days: trends.average7Days,
        ),
        const SizedBox(height: 16),
        CalendarHeatmap(
          month: _calendarMonth,
          entries: controller.entries,
          settings: controller.settings,
          today: controller.now,
          onMonthChanged: (next) => setState(() => _calendarMonth = next),
          onDaySelected: widget.onDaySelected,
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            key: const ValueKey('monthly-summary-row'),
            children: [
              Icon(
                Icons.calendar_month_rounded,
                size: 18,
                color: colors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${MoodDateUtils.monthYearLabel(_calendarMonth)}: ${monthly.entryCount} ${monthly.entryCount == 1 ? 'check-in' : 'check-ins'}',
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (monthly.averageMood != null)
                Text(
                  'Avg ${monthly.averageMood!.toStringAsFixed(2)} (${monthly.worstMood}–${monthly.bestMood})',
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (controller.entries.isEmpty)
          EmptyStateCard(
            icon: Icons.auto_graph_rounded,
            title: 'Patterns unlock as you check in',
            message:
                'Tap today or any past day on the calendar above to start seeing 7-day trends, best weekdays, and tag correlations.',
            actionLabel: 'Log today',
            onAction: () => widget.onDaySelected(controller.now),
          )
        else ...[
          _StitchCard(
            brightness: brightness,
            colors: colors,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Mood trend',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 7, label: Text('7d')),
                        ButtonSegment(value: 30, label: Text('30d')),
                      ],
                      selected: {_chartDays},
                      onSelectionChanged: (values) {
                        setState(() => _chartDays = values.first);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                MoodLineChart(points: series),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _StitchCard(
            brightness: brightness,
            colors: colors,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Weekly & 30-day insights',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  MoodInsightsHelper.summarizeWeek(trends),
                  key: const ValueKey('weekly-summary-caption'),
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),
                _InsightRow(
                  label: '7-day average',
                  value: trends.average7Days != null
                      ? '${trends.average7Days!.toStringAsFixed(2)} / 5 (${trends.entriesLast7Days}d)'
                      : 'No entries this week',
                ),
                _InsightRow(
                  label: '30-day average',
                  value: trends.average30Days != null
                      ? '${trends.average30Days!.toStringAsFixed(2)} / 5 (${trends.entriesLast30Days}d)'
                      : 'No entries in 30 days',
                ),
                _InsightRow(
                  label: 'Recent trend',
                  value: trends.delta7Days != null
                      ? '${_trendLabel(trends.direction)} (${trends.delta7Days! >= 0 ? '+' : ''}${trends.delta7Days!.toStringAsFixed(2)})'
                      : _trendLabel(trends.direction),
                ),
                if (trends.bestWeekday != null)
                  _InsightRow(
                    label: 'Best day of week',
                    value:
                        '${MoodDateUtils.weekdayFullLabel(trends.bestWeekday!.weekday)} (${trends.bestWeekday!.average.toStringAsFixed(2)})',
                  ),
                if (trends.worstWeekday != null &&
                    trends.worstWeekday!.weekday != trends.bestWeekday?.weekday)
                  _InsightRow(
                    label: 'Lowest day of week',
                    value:
                        '${MoodDateUtils.weekdayFullLabel(trends.worstWeekday!.weekday)} (${trends.worstWeekday!.average.toStringAsFixed(2)})',
                  ),
              ],
            ),
          ),
          if (showBestWorstCards) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                if (trends.bestWeekday != null)
                  Expanded(
                    child: _HighlightDayCard(
                      title: 'Best Day',
                      weekday: trends.bestWeekday!,
                      settings: controller.settings,
                      brightness: brightness,
                      colors: colors,
                      textTheme: textTheme,
                    ),
                  ),
                if (trends.bestWeekday != null &&
                    trends.worstWeekday != null &&
                    trends.worstWeekday!.weekday != trends.bestWeekday!.weekday)
                  const SizedBox(width: 12),
                if (trends.worstWeekday != null &&
                    trends.worstWeekday!.weekday != trends.bestWeekday?.weekday)
                  Expanded(
                    child: _HighlightDayCard(
                      title: 'Toughest Day',
                      weekday: trends.worstWeekday!,
                      settings: controller.settings,
                      brightness: brightness,
                      colors: colors,
                      textTheme: textTheme,
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          WeekdayBreakdownCard(weekdays: controller.weekdayAverages),
          const SizedBox(height: 16),
          MoodDistributionCard(
            entries: controller.entries,
            settings: controller.settings,
          ),
          if (frequencies.isNotEmpty) ...[
            const SizedBox(height: 16),
            _StitchCard(
              brightness: brightness,
              colors: colors,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Most common tags',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...frequencies.take(6).map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                item.tag,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${item.count}× (${item.percentage.round()}%)',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: (item.percentage / 100).clamp(0.0, 1.0),
                              minHeight: 8,
                              backgroundColor: colors.surfaceContainer
                                  .withValues(alpha: isDark ? 0.8 : 1.0),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
          if (correlations.isNotEmpty) ...[
            const SizedBox(height: 16),
            _StitchCard(
              brightness: brightness,
              colors: colors,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tag mood correlations',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Average mood on days with each tag compared to days without it.',
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...correlations.map(
                    (c) => CorrelationTile(correlation: c),
                  ),
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _StitchCard extends StatelessWidget {
  const _StitchCard({
    required this.brightness,
    required this.colors,
    required this.child,
  });

  final Brightness brightness;
  final ColorScheme colors;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant.withValues(
            alpha: brightness == Brightness.dark ? 0.35 : 0.55,
          ),
        ),
        boxShadow: AppTheme.softCardShadow(brightness),
      ),
      padding: const EdgeInsets.all(18),
      child: child,
    );
  }
}

class _HighlightDayCard extends StatelessWidget {
  const _HighlightDayCard({
    required this.title,
    required this.weekday,
    required this.settings,
    required this.brightness,
    required this.colors,
    required this.textTheme,
  });

  final String title;
  final WeekdayAverage weekday;
  final dynamic settings;
  final Brightness brightness;
  final ColorScheme colors;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final level = MoodLevel.fromAverage(weekday.average);
    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant.withValues(
            alpha: brightness == Brightness.dark ? 0.35 : 0.55,
          ),
        ),
        boxShadow: AppTheme.softCardShadow(brightness),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              MoodFaceAvatar(level: level, size: 30, showHalo: false),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            MoodDateUtils.weekdayFullLabel(weekday.weekday),
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            'Avg ${settings.labelFor(level)} (${weekday.average.toStringAsFixed(1)})',
            style: textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
