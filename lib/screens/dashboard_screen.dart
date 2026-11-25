import 'package:material_ui/material_ui.dart';

import '../models/mood_entry.dart';
import '../models/mood_level.dart';
import '../state/mood_controller.dart';
import '../utils/date_utils.dart';
import '../utils/mood_insights_helper.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/entry_card.dart';
import '../widgets/mood_badge.dart';
import '../widgets/streak_banner.dart';

/// Home dashboard displaying today's check-in status, streaks, and recent entries.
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
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$greeting • ${MoodDateUtils.fullDateLabel(controller.now)}',
                style: textTheme.labelLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            Container(
              key: const ValueKey('weekly-progress-pill'),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colors.secondaryContainer.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${trendStats.entriesLast7Days}/7 this week',
                style: textTheme.labelSmall?.copyWith(
                  color: colors.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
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
        const SizedBox(height: 14),
        _TodayStatusCard(
          todayEntry: todayEntry,
          controller: controller,
          onCheckInTap: onCheckInTap,
          onEditEntryTap: onEditEntryTap,
          onQuickMoodTap: onQuickMoodTap,
        ),
        const SizedBox(height: 16),
        StreakBanner(
          streakInfo: streakInfo,
          average7Days: trendStats.average7Days,
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent journal entries',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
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

    if (todayEntry == null) {
      return Card(
        color: colors.primaryContainer.withValues(alpha: 0.55),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.pending_actions_rounded,
                    color: colors.onPrimaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Not checked in yet',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Take 30 seconds to rate your mood, tag what shaped your day, and jot down a short note.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onPrimaryContainer.withValues(alpha: 0.85),
                ),
              ),
              if (onQuickMoodTap != null) ...[
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: MoodLevel.values.map((level) {
                    final color = level.colorFor(brightness);
                    return Semantics(
                      button: true,
                      label:
                          'Quick check-in ${controller.settings.labelFor(level)}',
                      child: InkWell(
                        key: ValueKey('quick-mood-${level.score}'),
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => onQuickMoodTap!(level.score),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surface.withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(level.icon, color: color, size: 24),
                        ),
                      ),
                    );
                  }).toList(growable: false),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const ValueKey('dashboard-checkin-now'),
                onPressed: onCheckInTap,
                icon: const Icon(Icons.add_reaction_rounded),
                label: const Text('Check in now'),
              ),
            ],
          ),
        ),
      );
    }

    final entry = todayEntry!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: colors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Checked in today',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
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
              const SizedBox(height: 12),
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
                      (tag) => Chip(
                        label: Text(tag),
                        visualDensity: VisualDensity.compact,
                      ),
                    )
                    .toList(growable: false),
              ),
            ],
            const SizedBox(height: 12),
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
      ),
    );
  }
}
