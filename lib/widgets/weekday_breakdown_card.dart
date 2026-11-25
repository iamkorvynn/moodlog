import 'package:material_ui/material_ui.dart';

import '../models/mood_level.dart';
import '../models/mood_stats.dart';
import '../utils/date_utils.dart';

/// Displays average mood bars across Monday through Sunday.
class WeekdayBreakdownCard extends StatelessWidget {
  const WeekdayBreakdownCard({super.key, required this.weekdays});

  final List<WeekdayAverage> weekdays;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;
    final byWeekday = {for (final item in weekdays) item.weekday: item};

    return Semantics(
      container: true,
      label: 'Mood average by day of week across ${weekdays.length} weekdays',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mood by day of week',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (index) {
                  final weekday = index + 1;
                  final data = byWeekday[weekday];
                  final avg = data?.average;
                  final barColor = avg != null
                      ? MoodLevel.fromAverage(avg).colorFor(brightness)
                      : colors.surfaceContainerHighest;
                  final fillFraction = avg != null
                      ? ((avg / 5.0).clamp(0.12, 1.0))
                      : 0.08;

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            avg != null ? avg.toStringAsFixed(1) : '—',
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            height: 76,
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                heightFactor: fillFraction,
                                widthFactor: 0.72,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: avg != null
                                        ? barColor
                                        : barColor.withValues(alpha: 0.4),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            MoodDateUtils.weekdayShortLabel(weekday),
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colors.onSurfaceVariant,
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
        ),
      ),
    );
  }
}
