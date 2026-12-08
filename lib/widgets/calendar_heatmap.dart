import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/mood_entry.dart';
import '../models/mood_level.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';

/// Interactive monthly calendar heatmap tinted by each day's logged mood color.
class CalendarHeatmap extends StatelessWidget {
  const CalendarHeatmap({
    super.key,
    required this.month,
    required this.entries,
    required this.settings,
    required this.onMonthChanged,
    required this.onDaySelected,
    this.today,
  });

  final DateTime month;
  final List<MoodEntry> entries;
  final AppSettings settings;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onDaySelected;
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;
    final referenceToday = MoodDateUtils.dateOnly(today ?? DateTime.now());
    final firstOfMonth = MoodDateUtils.startOfMonth(month);
    final totalDays = MoodDateUtils.daysInMonth(
      firstOfMonth.year,
      firstOfMonth.month,
    );
    final leadingBlanks = firstOfMonth.weekday - 1; // Monday = 0 blanks
    final entryByKey = {for (final entry in entries) entry.dateKey: entry};

    final cells = <Widget>[];
    for (var i = 0; i < leadingBlanks; i++) {
      cells.add(const SizedBox.shrink());
    }
    for (var day = 1; day <= totalDays; day++) {
      final date = DateTime(firstOfMonth.year, firstOfMonth.month, day);
      final dateKey = MoodDateUtils.formatDateKey(date);
      final entry = entryByKey[dateKey];
      final isToday = MoodDateUtils.isSameDay(date, referenceToday);
      final isFuture = date.isAfter(referenceToday);
      final moodLevel = entry != null ? MoodLevel.fromScore(entry.mood) : null;
      final moodColor = moodLevel?.colorFor(brightness);

      cells.add(
        Semantics(
          button: !isFuture,
          excludeSemantics: true,
          label: moodLevel != null
              ? '$dateKey${isToday ? ' (today)' : ''}: ${settings.labelFor(moodLevel)}'
              : '$dateKey${isToday ? ' (today)' : ''}: no check-in',
          child: InkWell(
            key: ValueKey('calendar-day-$dateKey'),
            borderRadius: BorderRadius.circular(12),
            onTap: isFuture ? null : () => onDaySelected(date),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: moodColor != null
                    ? moodColor.withValues(alpha: 0.9)
                    : isFuture
                    ? colors.surfaceContainer.withValues(alpha: 0.45)
                    : colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: isToday
                    ? Border.all(color: colors.primary, width: 2)
                    : null,
              ),
              child: Text(
                '$day',
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: isToday || entry != null
                      ? FontWeight.w800
                      : FontWeight.w500,
                  color: moodColor != null
                      ? Colors.white
                      : isFuture
                      ? colors.onSurface.withValues(alpha: 0.35)
                      : colors.onSurface,
                ),
              ),
            ),
          ),
        ),
      );
    }

    final prevMonth = DateTime(firstOfMonth.year, firstOfMonth.month - 1, 1);
    final nextMonth = DateTime(firstOfMonth.year, firstOfMonth.month + 1, 1);
    final canGoNext = !nextMonth.isAfter(
      DateTime(referenceToday.year, referenceToday.month, 1),
    );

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
              IconButton(
                key: const ValueKey('calendar-prev-month'),
                tooltip: 'Previous month',
                onPressed: () => onMonthChanged(prevMonth),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  MoodDateUtils.monthYearLabel(firstOfMonth),
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('calendar-next-month'),
                tooltip: 'Next month',
                onPressed: canGoNext ? () => onMonthChanged(nextMonth) : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(7, (index) {
              return Expanded(
                child: Text(
                  MoodDateUtils.weekdayShortLabel(index + 1),
                  textAlign: TextAlign.center,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            children: cells,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: MoodLevel.values
                .map((level) {
                  final color = level.colorFor(brightness);
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        settings.labelFor(level),
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  );
                })
                .toList(growable: false),
          ),
        ],
      ),
    );
  }
}
