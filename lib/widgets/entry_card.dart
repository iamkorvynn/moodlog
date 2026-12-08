import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/mood_entry.dart';
import '../models/mood_level.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import 'mood_face_avatar.dart';

/// Summary card for a logged daily check-in and journal entry, styled after Stitch.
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
    final brightness = Theme.of(context).brightness;
    final level = MoodLevel.fromScore(entry.mood);
    final moodColor = level.colorFor(brightness);
    final moodLabel = settings.labelFor(level);
    final dayLabel = MoodDateUtils.relativeDayLabel(entry.date, now: now);
    final shortDate = MoodDateUtils.shortDateLabel(entry.date);
    final showSubtitleDate = dayLabel == 'Today' || dayLabel == 'Yesterday';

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
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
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
                    MoodFaceAvatar(
                      level: level,
                      size: 40,
                      showHalo: true,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  moodLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: moodColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '•',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  dayLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (showSubtitleDate)
                            Text(
                              shortDate,
                              style: textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (onCopyTap != null)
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
                      )
                    else if (onTap != null)
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: colors.onSurfaceVariant.withValues(alpha: 0.65),
                      ),
                  ],
                ),
                if (entry.hasNote) ...[
                  const SizedBox(height: 11),
                  Text(
                    entry.note,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      height: 1.45,
                      color: colors.onSurface,
                    ),
                  ),
                ],
                if (entry.tags.isNotEmpty) ...[
                  const SizedBox(height: 11),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: entry.tags.asMap().entries.map((item) {
                      final isFirst = item.key == 0;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isFirst
                              ? colors.secondaryContainer.withValues(alpha: 0.85)
                              : colors.surfaceContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          item.value,
                          style: textTheme.labelSmall?.copyWith(
                            color: isFirst
                                ? colors.onSecondaryContainer
                                : colors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(growable: false),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
