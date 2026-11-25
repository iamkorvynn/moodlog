import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/mood_level.dart';
import '../state/mood_controller.dart';
import '../utils/export_formatter.dart';
import '../widgets/text_prompt_dialog.dart';

/// App preferences: daily reminders, theme, custom mood labels, tags, export, and reset.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final MoodController controller;

  void _showSnackBar(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickReminderTime(BuildContext context) async {
    final current = controller.settings.reminderTime;
    final picked = await showTimePicker(
      context: context,
      initialTime: current,
    );
    if (picked == null || !context.mounted) return;
    await controller.updateReminder(
      enabled: controller.settings.reminderEnabled,
      hour: picked.hour,
      minute: picked.minute,
    );
    if (!context.mounted) return;
    _showSnackBar(
      context,
      'Reminder time set to ${ExportFormatter.formatTimeOfDay(picked.hour, picked.minute)}.',
    );
  }

  Future<void> _editMoodLabel(BuildContext context, MoodLevel level) async {
    final updated = await TextPromptDialog.show(
      context,
      title: 'Rename "${level.defaultLabel}" (${level.score}/5)',
      labelText: 'Custom label',
      confirmLabel: 'Save',
      initialValue: controller.settings.labelFor(level),
      hintText: level.defaultLabel,
      maxLength: 18,
      inputKey: ValueKey('mood-label-input-${level.score}'),
      confirmKey: const ValueKey('confirm-mood-label'),
    );

    if (updated != null && context.mounted) {
      await controller.updateMoodLabel(level.score, updated);
    }
  }

  Future<void> _addTagDialog(BuildContext context) async {
    final created = await TextPromptDialog.show(
      context,
      title: 'Add Custom Tag',
      labelText: 'Tag name',
      confirmLabel: 'Add',
      hintText: 'e.g., Reading, Therapy, Outdoors',
      textCapitalization: TextCapitalization.words,
      inputKey: const ValueKey('settings-custom-tag-input'),
      confirmKey: const ValueKey('settings-confirm-add-tag'),
    );

    if (created != null && created.isNotEmpty && context.mounted) {
      await controller.addCustomTag(created);
      if (!context.mounted) return;
      _showSnackBar(context, 'Tag "$created" added.');
    }
  }

  Future<void> _showExportTextDialog(
    BuildContext context, {
    required String title,
    required String payload,
    required String copyLabel,
    required String copiedMessage,
    required Key previewKey,
    required Key copyButtonKey,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              payload,
              key: previewKey,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            key: copyButtonKey,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: payload));
              if (!dialogContext.mounted) return;
              Navigator.of(dialogContext).pop();
              if (!context.mounted) return;
              _showSnackBar(context, copiedMessage);
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: Text(copyLabel),
          ),
        ],
      ),
    );
  }

  Future<void> _showExportDialog(BuildContext context) {
    return _showExportTextDialog(
      context,
      title: 'Export MoodLog Data (JSON)',
      payload: controller.exportJson(),
      copyLabel: 'Copy JSON',
      copiedMessage: 'Export JSON copied to clipboard.',
      previewKey: const ValueKey('export-json-preview'),
      copyButtonKey: const ValueKey('copy-export-json'),
    );
  }

  Future<void> _showPlainTextExportDialog(BuildContext context) {
    return _showExportTextDialog(
      context,
      title: 'Export Journal (Plain Text)',
      payload: controller.exportPlainText(),
      copyLabel: 'Copy Text',
      copiedMessage: 'Plain-text journal copied to clipboard.',
      previewKey: const ValueKey('export-text-preview'),
      copyButtonKey: const ValueKey('copy-export-text'),
    );
  }

  Future<void> _showMarkdownExportDialog(BuildContext context) {
    return _showExportTextDialog(
      context,
      title: 'Export Journal (Markdown)',
      payload: ExportFormatter.toMarkdownJournal(
        entries: controller.entries,
        settings: controller.settings,
      ),
      copyLabel: 'Copy Markdown',
      copiedMessage: 'Markdown journal copied to clipboard.',
      previewKey: const ValueKey('export-markdown-preview'),
      copyButtonKey: const ValueKey('copy-export-markdown'),
    );
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all MoodLog data?'),
        content: const Text(
          'This permanently deletes all mood check-ins, journal notes, custom tags, and resets preferences to defaults.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('confirm-clear-all-data'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear Everything'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await controller.clearAllData();
      if (!context.mounted) return;
      _showSnackBar(context, 'All MoodLog data cleared.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final settings = controller.settings;
    final customTags = controller.tags.where((t) => !t.isDefault).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        _SectionTitle('Daily Reminder', textTheme: textTheme),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                key: const ValueKey('reminder-toggle'),
                title: const Text('Daily check-in reminder'),
                subtitle: Text(
                  settings.reminderEnabled
                      ? 'Scheduled daily at ${ExportFormatter.formatTimeOfDay(settings.reminderHour, settings.reminderMinute)}'
                      : 'Reminders paused',
                ),
                value: settings.reminderEnabled,
                onChanged: (enabled) async {
                  final granted = await controller.updateReminder(
                    enabled: enabled,
                    hour: settings.reminderHour,
                    minute: settings.reminderMinute,
                  );
                  if (!context.mounted) return;
                  if (enabled && !granted) {
                    _showSnackBar(
                      context,
                      'Notification permission was not granted.',
                    );
                  }
                },
              ),
              const Divider(height: 1),
              ListTile(
                key: const ValueKey('reminder-time-tile'),
                leading: const Icon(Icons.schedule_rounded),
                title: const Text('Reminder time'),
                trailing: Text(
                  ExportFormatter.formatTimeOfDay(
                    settings.reminderHour,
                    settings.reminderMinute,
                  ),
                  style: textTheme.titleSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () => _pickReminderTime(context),
              ),
              const Divider(height: 1),
              ListTile(
                key: const ValueKey('test-reminder-tile'),
                leading: const Icon(Icons.notifications_active_outlined),
                title: const Text('Send test notification'),
                onTap: () async {
                  await controller.sendTestReminder();
                  if (!context.mounted) return;
                  _showSnackBar(context, 'Test notification triggered.');
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _SectionTitle('Appearance', textTheme: textTheme),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: SegmentedButton<AppThemePreference>(
              key: const ValueKey('theme-mode-selector'),
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                visualDensity: VisualDensity.compact,
              ),
              segments: AppThemePreference.values
                  .map(
                    (pref) => ButtonSegment<AppThemePreference>(
                      value: pref,
                      label: Text(pref.label),
                    ),
                  )
                  .toList(growable: false),
              selected: {settings.themePreference},
              onSelectionChanged: (selected) {
                controller.updateThemePreference(selected.first);
              },
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: _SectionTitle('Mood Labels', textTheme: textTheme)),
            TextButton(
              key: const ValueKey('reset-mood-labels-button'),
              onPressed: controller.resetMoodLabels,
              child: const Text('Reset defaults'),
            ),
          ],
        ),
        Card(
          child: Column(
            children: MoodLevel.values.map((level) {
              final color = level.colorFor(Theme.of(context).brightness);
              return ListTile(
                key: ValueKey('mood-label-tile-${level.score}'),
                leading: Icon(level.icon, color: color),
                title: Text(settings.labelFor(level)),
                subtitle: Text('Level ${level.score} • ${level.description}'),
                trailing: const Icon(Icons.edit_outlined, size: 18),
                onTap: () => _editMoodLabel(context, level),
              );
            }).toList(growable: false),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: _SectionTitle('Custom Tags', textTheme: textTheme)),
            TextButton.icon(
              key: const ValueKey('settings-add-tag-button'),
              onPressed: () => _addTagDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add tag'),
            ),
          ],
        ),
        Card(
          child: customTags.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No custom tags yet. Default tags (Work, Family, Health, Friends, Sleep, Exercise) are always available.',
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(14),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: customTags
                        .map(
                          (tag) => InputChip(
                            key: ValueKey('custom-tag-chip-${tag.name}'),
                            label: Text(tag.name),
                            deleteIcon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                            ),
                            onDeleted: () =>
                                controller.deleteCustomTag(tag.name),
                          ),
                        )
                        .toList(growable: false),
                  ),
                ),
        ),
        const SizedBox(height: 20),
        _SectionTitle('Data & Backup', textTheme: textTheme),
        Card(
          child: Column(
            children: [
              ListTile(
                key: const ValueKey('export-data-tile'),
                leading: const Icon(Icons.download_rounded),
                title: const Text('Export data as JSON'),
                subtitle: Text(
                  '${controller.entries.length} check-in(s) stored locally',
                ),
                onTap: () => _showExportDialog(context),
              ),
              const Divider(height: 1),
              ListTile(
                key: const ValueKey('export-text-tile'),
                leading: const Icon(Icons.description_outlined),
                title: const Text('Export journal as plain text'),
                subtitle: const Text('Readable summary of dates, moods, and notes'),
                onTap: () => _showPlainTextExportDialog(context),
              ),
              const Divider(height: 1),
              ListTile(
                key: const ValueKey('export-markdown-tile'),
                leading: const Icon(Icons.article_outlined),
                title: const Text('Export journal as Markdown'),
                subtitle: const Text('Formatted headings and tags for notes apps'),
                onTap: () => _showMarkdownExportDialog(context),
              ),
              const Divider(height: 1),
              ListTile(
                key: const ValueKey('clear-all-data-tile'),
                leading: Icon(Icons.delete_forever_rounded, color: colors.error),
                title: Text(
                  'Clear all data',
                  style: TextStyle(color: colors.error),
                ),
                subtitle: const Text(
                  'Delete all check-ins, journal notes, and custom tags',
                ),
                onTap: () => _confirmClearAll(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _SectionTitle('Privacy & About', textTheme: textTheme),
        const Card(
          key: ValueKey('about-privacy-card'),
          child: ListTile(
            leading: Icon(Icons.lock_outline_rounded),
            title: Text('MoodLog • 100% Local-Only'),
            subtitle: Text(
              'No accounts, no cloud sync, no trackers. Everything stays in your device SQLite database.',
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {required this.textTheme});

  final String title;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title,
        style: textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
