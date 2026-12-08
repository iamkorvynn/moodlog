import 'package:material_ui/material_ui.dart';

import '../models/mood_stats.dart';
import '../theme/app_theme.dart';

/// Displays current streak, longest streak, and 7-day average in a warm Stitch-styled peach card.
class StreakBanner extends StatelessWidget {
  const StreakBanner({
    super.key,
    required this.streakInfo,
    this.average7Days,
  });

  final StreakInfo streakInfo;
  final double? average7Days;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Semantics(
      container: true,
      excludeSemantics: true,
      label:
          'Current streak ${streakInfo.currentStreak} days, longest streak ${streakInfo.longestStreak} days',
      child: Container(
        decoration: BoxDecoration(
          color: colors.secondaryContainer.withValues(
            alpha: isDark ? 0.65 : 0.78,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: colors.primary.withValues(alpha: isDark ? 0.25 : 0.16),
          ),
          boxShadow: AppTheme.softCardShadow(brightness),
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: _MetricTile(
                icon: Icons.local_fire_department_rounded,
                iconColor: colors.primary,
                value: '${streakInfo.currentStreak}',
                unit: streakInfo.currentStreak == 1 ? 'day' : 'days',
                label: 'Current streak',
                textTheme: textTheme,
                colors: colors,
                highlight: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricTile(
                icon: Icons.emoji_events_rounded,
                iconColor: colors.tertiary,
                value: '${streakInfo.longestStreak}',
                unit: streakInfo.longestStreak == 1 ? 'day' : 'days',
                label: 'Longest ever',
                textTheme: textTheme,
                colors: colors,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricTile(
                icon: Icons.insights_rounded,
                iconColor: colors.secondary,
                value: average7Days != null
                    ? average7Days!.toStringAsFixed(1)
                    : '—',
                unit: average7Days != null ? '/ 5' : '',
                label: '7-day avg',
                textTheme: textTheme,
                colors: colors,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.unit,
    required this.label,
    required this.textTheme,
    required this.colors,
    this.highlight = false,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String unit;
  final String label;
  final TextTheme textTheme;
  final ColorScheme colors;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: iconColor, size: 17),
          ),
          const SizedBox(height: 8),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: highlight ? colors.primary : colors.onSurface,
              ),
              children: [
                TextSpan(text: value),
                if (unit.isNotEmpty)
                  TextSpan(
                    text: ' $unit',
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
