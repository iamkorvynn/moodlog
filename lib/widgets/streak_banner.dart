import 'package:material_ui/material_ui.dart';

import '../models/mood_stats.dart';

/// Displays current streak, longest streak, and total check-ins in a warm hero card.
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

    return Semantics(
      container: true,
      excludeSemantics: true,
      label:
          'Current streak ${streakInfo.currentStreak} days, longest streak ${streakInfo.longestStreak} days',
      child: Card(
        color: colors.surfaceContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                ),
              ),
              _Divider(color: colors.outlineVariant),
              Expanded(
                child: _MetricTile(
                  icon: Icons.emoji_events_rounded,
                  iconColor: colors.secondary,
                  value: '${streakInfo.longestStreak}',
                  unit: streakInfo.longestStreak == 1 ? 'day' : 'days',
                  label: 'Longest ever',
                  textTheme: textTheme,
                  colors: colors,
                ),
              ),
              _Divider(color: colors.outlineVariant),
              Expanded(
                child: _MetricTile(
                  icon: Icons.insights_rounded,
                  iconColor: colors.tertiary,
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
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 44,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      color: color.withValues(alpha: 0.4),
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
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String unit;
  final String label;
  final TextTheme textTheme;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(height: 6),
        RichText(
          text: TextSpan(
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.onSurface,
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
          style: textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
