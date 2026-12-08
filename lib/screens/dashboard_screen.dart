import 'package:material_ui/material_ui.dart';

import '../models/mood_entry.dart';
import '../models/mood_level.dart';
import '../state/mood_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../utils/mood_insights_helper.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/entry_card.dart';
import '../widgets/mood_badge.dart';
import '../widgets/mood_face_avatar.dart';
import '../widgets/streak_banner.dart';

/// Home dashboard displaying today's check-in status, streaks, week strip, and recent entries.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onCheckInTap,
    required this.onEditEntryTap,
    required this.onViewAllJournal,
    this.onQuickMoodTap,
  });

  final MoodController controller;
  final VoidCallback onCheckInTap;
  final ValueChanged<MoodEntry> onEditEntryTap;
  final VoidCallback onViewAllJournal;
  final ValueChanged<int>? onQuickMoodTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final todayEntry = controller.todayEntry;
    final streakInfo = controller.streakInfo;
    final trendStats = controller.trendStats;
    final recent = controller.recentEntries(limit: 4);
    final greeting = MoodDateUtils.greetingForHour(controller.now.hour);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$greeting • ${MoodDateUtils.fullDateLabel(controller.now)}',
                style: textTheme.labelLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              key: const ValueKey('weekly-progress-pill'),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: colors.secondaryContainer.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${trendStats.entriesLast7Days}/7 this week',
                style: textTheme.labelSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          todayEntry != null
              ? 'Today is checked in'
              : 'Ready for today’s check-in?',
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          MoodInsightsHelper.summarizeStreak(streakInfo),
          key: const ValueKey('dashboard-streak-subtitle'),
          style: textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        _TodayStatusCard(
          todayEntry: todayEntry,
          controller: controller,
          onCheckInTap: onCheckInTap,
          onEditEntryTap: onEditEntryTap,
          onQuickMoodTap: onQuickMoodTap,
        ),
        const SizedBox(height: 14),
        StreakBanner(
          streakInfo: streakInfo,
          average7Days: trendStats.average7Days,
        ),
        const SizedBox(height: 14),
        _WeekStripCard(controller: controller),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent journal entries',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (controller.entries.isNotEmpty)
              TextButton(
                onPressed: onViewAllJournal,
                child: const Text('View all'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (recent.isEmpty)
          EmptyStateCard(
            icon: Icons.wb_sunny_outlined,
            title: 'Your mood log starts here',
            message:
                'No entries yet. Log your first daily check-in to begin tracking your mood, streaks, and patterns.',
            actionLabel: 'Check in now',
            onAction: onCheckInTap,
          )
        else
          ...recent.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: EntryCard(
                entry: entry,
                settings: controller.settings,
                now: controller.now,
                onTap: () => onEditEntryTap(entry),
              ),
            ),
          ),
      ],
    );
  }
}

class _TodayStatusCard extends StatelessWidget {
  const _TodayStatusCard({
    required this.todayEntry,
    required this.controller,
    required this.onCheckInTap,
    required this.onEditEntryTap,
    this.onQuickMoodTap,
  });

  final MoodEntry? todayEntry;
  final MoodController controller;
  final VoidCallback onCheckInTap;
  final ValueChanged<MoodEntry> onEditEntryTap;
  final ValueChanged<int>? onQuickMoodTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    if (todayEntry == null) {
      return Container(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: colors.outlineVariant.withValues(
              alpha: isDark ? 0.35 : 0.55,
            ),
          ),
          boxShadow: AppTheme.softCardShadow(brightness),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily check-in',
                        style: textTheme.labelMedium?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Not checked in yet',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Take a quiet moment to notice your mood, tag what shaped your day, and add a short note.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                const MoodFaceAvatar(
                  level: MoodLevel.good,
                  size: 58,
                  showHalo: true,
                ),
              ],
            ),
            if (onQuickMoodTap != null) ...[
              const SizedBox(height: 16),
              Material(
                type: MaterialType.transparency,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: MoodLevel.values.map((level) {
                    final label = controller.settings.labelFor(level);
                    return Expanded(
                      child: Semantics(
                        button: true,
                        label: 'Quick check-in $label',
                        child: InkWell(
                          key: ValueKey('quick-mood-${level.score}'),
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => onQuickMoodTap!(level.score),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                MoodFaceAvatar(
                                  level: level,
                                  size: 36,
                                  showHalo: false,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.labelSmall?.copyWith(
                                    fontSize: 11,
                                    color: colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(growable: false),
                ),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const ValueKey('dashboard-checkin-now'),
              onPressed: onCheckInTap,
              icon: const Icon(Icons.edit_note_rounded),
              label: const Text('Check in now'),
            ),
          ],
        ),
      );
    }

    final entry = todayEntry!;
    final level = MoodLevel.fromScore(entry.mood);
    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant.withValues(
            alpha: isDark ? 0.35 : 0.55,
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
              MoodFaceAvatar(level: level, size: 44, showHalo: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Checked in today',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      MoodDateUtils.shortDateLabel(entry.date),
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              MoodBadge(
                moodScore: entry.mood,
                settings: controller.settings,
              ),
            ],
          ),
          if (entry.hasNote) ...[
            const SizedBox(height: 14),
            Text(
              entry.note,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium?.copyWith(height: 1.45),
            ),
          ],
          if (entry.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: entry.tags
                  .map(
                    (tag) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: colors.secondaryContainer.withValues(alpha: 0.78),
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
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: const ValueKey('dashboard-edit-today'),
              onPressed: () => onEditEntryTap(entry),
              icon: const Icon(Icons.edit_rounded, size: 18),
              label: const Text('Edit today’s check-in'),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekStripCard extends StatelessWidget {
  const _WeekStripCard({required this.controller});

  final MoodController controller;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final points = controller.moodSeries(7);
    final rangeLabel = points.isEmpty
        ? ''
        : '${MoodDateUtils.shortDateLabel(points.first.date)} – ${MoodDateUtils.shortDateLabel(points.last.date)}';

    return Container(
      key: const ValueKey('dashboard-week-strip'),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant.withValues(
            alpha: isDark ? 0.35 : 0.55,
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
                  'This week',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                rangeLabel,
                style: textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: points.map((point) {
              final isToday = MoodDateUtils.isSameDay(
                point.date,
                controller.now,
              );
              final weekdayLabel = MoodDateUtils.weekdayShortLabel(
                point.date.weekday,
              );
              final level =
                  point.mood != null ? MoodLevel.fromScore(point.mood!) : null;

              return Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: isToday
                            ? Border.all(color: colors.primary, width: 2)
                            : null,
                      ),
                      child: level != null
                          ? MoodFaceAvatar(
                              level: level,
                              size: 32,
                              showHalo: false,
                            )
                          : Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: colors.surfaceContainer,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: colors.outlineVariant.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      weekdayLabel,
                      style: textTheme.labelSmall?.copyWith(
                        fontSize: 11,
                        fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                        color:
                            isToday ? colors.primary : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(growable: false),
          ),
        ],
      ),
    );
  }
}
