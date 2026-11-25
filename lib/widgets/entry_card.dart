import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/mood_entry.dart';
import '../utils/date_utils.dart';
import 'mood_badge.dart';

/// Summary card for a logged daily check-in and journal entry.
class EntryCard extends StatelessWidget {
  const EntryCard({
    super.key,
    required this.entry,
    required this.settings,
    this.now,
    this.onTap,
    this.onCopyTap,
  });

  final MoodEntry entry;
  final AppSettings settings;
  final DateTime? now;
  final VoidCallback? onTap;
  final VoidCallback? onCopyTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final dayLabel = MoodDateUtils.relativeDayLabel(entry.date, now: now);
    final shortDate = MoodDateUtils.shortDateLabel(entry.date);
    final showSubtitleDate = dayLabel == 'Today' || dayLabel == 'Yesterday';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                          dayLabel,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (showSubtitleDate)
                          Text(
                            shortDate,
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  MoodBadge(
                    moodScore: entry.mood,
                    settings: settings,
                    compact: true,
                  ),
                  if (onCopyTap != null) ...[
                    const SizedBox(width: 4),
                    IconButton(
                      key: ValueKey('copy-entry-${entry.dateKey}'),
                      tooltip: 'Copy entry text',
                      visualDensity: VisualDensity.compact,
                      onPressed: onCopyTap,
                      icon: Icon(
                        Icons.copy_rounded,
                        size: 18,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
              if (entry.hasNote) ...[
                const SizedBox(height: 10),
                Text(
                  entry.note,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(height: 1.4),
                ),
              ],
              if (entry.tags.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: entry.tags
                      .map(
                        (tag) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colors.secondaryContainer.withValues(
                              alpha: 0.65,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            tag,
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.onSecondaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                      .toList(growable: false),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
