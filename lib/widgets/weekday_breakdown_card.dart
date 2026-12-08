import 'package:material_ui/material_ui.dart';

import '../models/mood_level.dart';
import '../models/mood_stats.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';

/// Displays average mood pill tracks across Monday through Sunday, matching Stitch Patterns.
class WeekdayBreakdownCard extends StatelessWidget {
  const WeekdayBreakdownCard({super.key, required this.weekdays});

  final List<WeekdayAverage> weekdays;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;
    final byWeekday = {for (final item in weekdays) item.weekday: item};

    int? bestWeekday;
    double bestAvg = -1;
    for (final item in weekdays) {
      if (item.average > bestAvg) {
        bestAvg = item.average;
        bestWeekday = item.weekday;
      }
    }

    return Semantics(
      container: true,
      label: 'Mood average by day of week across ${weekdays.length} weekdays',
      child: Container(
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mood by day of week',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Average mood across days',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (bestWeekday != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Best: ${MoodDateUtils.weekdayShortLabel(bestWeekday)}',
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 56,
                  child: Divider(
                    height: 1,
                    color: colors.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(7, (index) {
                    final weekday = index + 1;
                    final data = byWeekday[weekday];
                    final avg = data?.average;
                    final isBest = avg != null && weekday == bestWeekday;
                    final dotColor = avg != null
                        ? MoodLevel.fromAverage(avg).colorFor(brightness)
                        : colors.surfaceContainerHighest;
                    final fillFraction = avg != null
                        ? ((avg / 5.0).clamp(0.24, 1.0))
                        : 0.18;

                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              avg != null ? avg.toStringAsFixed(1) : '—',
                              style: textTheme.labelSmall?.copyWith(
                                color: isBest
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                                fontWeight:
                                    isBest ? FontWeight.w800 : FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            SizedBox(
                              height: 92,
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: fillFraction,
                                  child: Container(
                                    width: 28,
                                    padding: const EdgeInsets.only(top: 4),
                                    decoration: BoxDecoration(
                                      color: isBest
                                          ? colors.secondaryContainer
                                              .withValues(alpha: 0.78)
                                          : colors.surfaceContainer,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    alignment: Alignment.topCenter,
                                    child: Container(
                                      width: 18,
                                      height: 18,
                                      decoration: BoxDecoration(
                                        color: avg != null
                                            ? dotColor
                                            : dotColor.withValues(alpha: 0.45),
                                        shape: BoxShape.circle,
                                        border: isBest
                                            ? Border.all(
                                                color: colors
                                                    .surfaceContainerLowest,
                                                width: 2,
                                              )
                                            : null,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              MoodDateUtils.weekdayShortLabel(weekday),
                              style: textTheme.labelSmall?.copyWith(
                                fontWeight:
                                    isBest ? FontWeight.w800 : FontWeight.w600,
                                color: isBest
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
