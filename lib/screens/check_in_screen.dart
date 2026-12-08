import 'package:material_ui/material_ui.dart';

import '../models/mood_entry.dart';
import '../models/mood_level.dart';
import '../state/mood_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/mood_selector.dart';
import '../widgets/tag_chip_selector.dart';

/// Add/Edit daily mood check-in form styled after the Stitch Check-in design.
class CheckInScreen extends StatefulWidget {
  const CheckInScreen({
    super.key,
    required this.controller,
    this.initialDate,
    this.initialMood,
  });

  final MoodController controller;
  final DateTime? initialDate;
  final int? initialMood;

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _noteController;

  late DateTime _selectedDate;
  int? _selectedMood;
  late List<String> _selectedTags;
  bool _showMoodError = false;
  bool _isSaving = false;

  MoodEntry? get _existingEntry => widget.controller.entryForDate(_selectedDate);

  @override
  void initState() {
    super.initState();
    _selectedDate = MoodDateUtils.dateOnly(
      widget.initialDate ?? widget.controller.now,
    );
    _noteController = TextEditingController();
    _loadForDate(_selectedDate);
  }

  void _loadForDate(DateTime date) {
    final existing = widget.controller.entryForDate(date);
    _selectedMood = existing?.mood ?? widget.initialMood;
    _noteController.text = existing?.note ?? '';
    _selectedTags = List<String>.from(existing?.tags ?? const <String>[]);
    _showMoodError = false;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = MoodDateUtils.dateOnly(widget.controller.now);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isAfter(now) ? now : _selectedDate,
      firstDate: DateTime(2020, 1, 1),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = MoodDateUtils.dateOnly(picked);
      _loadForDate(_selectedDate);
    });
  }

  void _toggleTag(String tagName) {
    setState(() {
      final index = _selectedTags.indexWhere(
        (t) => t.toLowerCase() == tagName.toLowerCase(),
      );
      if (index >= 0) {
        _selectedTags.removeAt(index);
      } else {
        _selectedTags.add(tagName);
      }
    });
  }

  Future<void> _handleAddCustomTag(String name) async {
    final created = await widget.controller.addCustomTag(name);
    if (!mounted) return;
    setState(() {
      final exists = _selectedTags.any(
        (t) => t.toLowerCase() == created.name.toLowerCase(),
      );
      if (!exists) {
        _selectedTags.add(created.name);
      }
    });
  }

  Future<void> _save() async {
    final formValid = _formKey.currentState?.validate() ?? false;
    if (_selectedMood == null) {
      setState(() => _showMoodError = true);
    }
    if (!formValid || _selectedMood == null || _isSaving) return;

    setState(() => _isSaving = true);
    try {
      await widget.controller.saveCheckIn(
        date: _selectedDate,
        mood: _selectedMood!,
        note: _noteController.text,
        tags: _selectedTags,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _confirmDelete() async {
    final existing = _existingEntry;
    if (existing == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Check-In?'),
        content: Text(
          'Remove the mood check-in for ${MoodDateUtils.fullDateLabel(existing.date)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('confirm-delete-entry'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await widget.controller.deleteEntry(existing.dateKey);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;
    final existing = _existingEntry;
    final isEditing = existing != null;
    final isPastDate = !MoodDateUtils.isSameDay(
      _selectedDate,
      widget.controller.now,
    );
    final dateLabel = MoodDateUtils.relativeDayLabel(
      _selectedDate,
      now: widget.controller.now,
    );
    final selectedLevel = _selectedMood != null
        ? MoodLevel.fromScore(_selectedMood!)
        : null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Close check-in',
          onPressed: () => Navigator.of(context).pop(false),
          icon: const Icon(Icons.close_rounded),
        ),
        centerTitle: true,
        title: Text(
          isEditing ? 'Edit Check-In' : 'Daily Check-In',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (isEditing)
            IconButton(
              key: const ValueKey('delete-entry-button'),
              tooltip: 'Delete check-in',
              onPressed: _confirmDelete,
              icon: Icon(Icons.delete_outline_rounded, color: colors.error),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: colors.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Material(
                    type: MaterialType.transparency,
                    child: ListTile(
                      key: const ValueKey('checkin-date-picker'),
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer.withValues(alpha: 0.8),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.calendar_today_rounded,
                          size: 18,
                          color: colors.primary,
                        ),
                      ),
                      title: Text(
                        dateLabel,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        isEditing
                            ? 'Updating entry for ${MoodDateUtils.formatDateKey(_selectedDate)}'
                            : 'New entry for ${MoodDateUtils.formatDateKey(_selectedDate)}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      trailing: Text(
                        'Change',
                        style: textTheme.labelMedium?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onTap: _pickDate,
                    ),
                  ),
                ),
                if (isPastDate) ...[
                  const SizedBox(height: 10),
                  Container(
                    key: const ValueKey('past-date-banner'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.history_rounded,
                          size: 16,
                          color: colors.onSecondaryContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isEditing
                                ? 'Editing a past day check-in'
                                : 'Logging a check-in for a past day',
                            style: textTheme.labelMedium?.copyWith(
                              color: colors.onSecondaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  'How are you feeling?',
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                MoodSelector(
                  selectedMood: _selectedMood,
                  settings: widget.controller.settings,
                  onSelect: (score) {
                    setState(() {
                      _selectedMood = score;
                      _showMoodError = false;
                    });
                  },
                ),
                if (selectedLevel != null) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: selectedLevel
                            .colorFor(brightness)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${widget.controller.settings.labelFor(selectedLevel)} — ${selectedLevel.description}',
                        key: const ValueKey('selected-mood-description'),
                        style: textTheme.bodySmall?.copyWith(
                          color: selectedLevel.colorFor(brightness),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
                if (_showMoodError) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Please select a mood from 1 to 5.',
                    key: const ValueKey('mood-validation-error'),
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 26),
                Text(
                  'What’s been on your mind?',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                AnimatedBuilder(
                  animation: widget.controller,
                  builder: (context, _) {
                    return TagChipSelector(
                      availableTags: widget.controller.tags,
                      selectedTags: _selectedTags,
                      onToggleTag: _toggleTag,
                      onAddCustomTag: _handleAddCustomTag,
                    );
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  'Short journal note (optional)',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppTheme.softCardShadow(brightness),
                  ),
                  child: TextFormField(
                    key: const ValueKey('journal-note-field'),
                    controller: _noteController,
                    minLines: 4,
                    maxLines: 6,
                    maxLength: 1000,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText:
                          'Add a quick note about your day, thoughts, or highlights...',
                      suffixIcon: _noteController.text.isNotEmpty
                          ? IconButton(
                              key: const ValueKey('clear-note-button'),
                              tooltip: 'Clear note',
                              onPressed: () {
                                _noteController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                    ),
                    validator: (value) {
                      if (value != null && value.length > 1000) {
                        return 'Keep your note under 1,000 characters.';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  key: const ValueKey('save-checkin-button'),
                  onPressed: _isSaving ? null : _save,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(
                    isEditing ? 'Update Check-In' : 'Save Check-In',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
