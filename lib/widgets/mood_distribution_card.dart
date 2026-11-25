import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/mood_entry.dart';
import '../models/mood_level.dart';

/// Shows how often each mood level (1-5) appears across logged entries.
class MoodDistributionCard extends StatelessWidget {
  const MoodDistributionCard({
    super.key,
    required this.entries,
    required this.settings,
  });

  final List<MoodEntry> entries;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;
    final total = entries.length;
    final counts = {for (final level in MoodLevel.values) level.score: 0};
    for (final entry in entries) {
      counts[entry.mood] = (counts[entry.mood] ?? 0) + 1;
    }

    return Semantics(
      container: true,
      label: 'Mood distribution across $total entries',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mood distribution',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              ...MoodLevel.values.reversed.map((level) {
                final count = counts[level.score] ?? 0;
                final ratio = total == 0 ? 0.0 : count / total;
                final color = level.colorFor(brightness);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Icon(level.icon, size: 18, color: color),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 68,
                        child: Text(
                          settings.labelFor(level),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 8,
                            color: color,
                            backgroundColor: colors.surfaceContainerHighest
                                .withValues(alpha: 0.45),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 34,
                        child: Text(
                          '$count',
                          textAlign: TextAlign.right,
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
