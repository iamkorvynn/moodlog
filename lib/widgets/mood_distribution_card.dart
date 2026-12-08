import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/mood_entry.dart';
import '../models/mood_level.dart';
import '../theme/app_theme.dart';
import 'mood_face_avatar.dart';

/// Shows how often each mood level (1-5) appears across logged entries, styled after Stitch.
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
                  child: Text(
                    'Mood distribution',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '$total ${total == 1 ? 'check-in' : 'check-ins'}',
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...MoodLevel.values.reversed.map((level) {
              final count = counts[level.score] ?? 0;
              final ratio = total == 0 ? 0.0 : count / total;
              final pct = (ratio * 100).round();
              final color = level.colorFor(brightness);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    MoodFaceAvatar(
                      level: level,
                      size: 28,
                      showHalo: false,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  settings.labelFor(level),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                '$count',
                                style: textTheme.labelSmall?.copyWith(
                                  color: colors.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                ' · $pct%',
                                style: textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 9,
                              color: color,
                              backgroundColor: colors.surfaceContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
