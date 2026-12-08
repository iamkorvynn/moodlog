import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/mood_entry.dart';
import '../models/mood_level.dart';
import '../state/mood_controller.dart';
import '../utils/date_utils.dart';
import '../utils/export_formatter.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/entry_card.dart';
import '../widgets/mood_face_avatar.dart';

/// Searchable journal history screen with month dividers and mood/tag filtering.
class JournalScreen extends StatefulWidget {
  const JournalScreen({
    super.key,
    required this.controller,
    required this.onEntryTap,
    required this.onNewCheckInTap,
  });

  final MoodController controller;
  final ValueChanged<MoodEntry> onEntryTap;
  final VoidCallback onNewCheckInTap;

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  int? _moodFilter;
  String? _tagFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _moodFilter = null;
      _tagFilter = null;
    });
  }

  Future<void> _copyEntry(BuildContext context, MoodEntry entry) async {
    final text = ExportFormatter.entryToPlainText(
      entry,
      widget.controller.settings,
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(content: Text('Journal entry copied to clipboard.')),
    );
  }

  List<_JournalListItem> _groupByMonth(List<MoodEntry> entries) {
    final groups = <String, List<MoodEntry>>{};
    for (final entry in entries) {
      final key = MoodDateUtils.monthYearLabel(entry.date);
      groups.putIfAbsent(key, () => []).add(entry);
    }

    final items = <_JournalListItem>[];
    for (final group in groups.entries) {
      items.add(
        _JournalListItem.header(
          monthLabel: group.key,
          count: group.value.length,
        ),
      );
      for (final entry in group.value) {
        items.add(_JournalListItem.entry(entry));
      }
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final allEntries = widget.controller.entries;
    final filtered = widget.controller.filterEntries(
      query: _query,
      moodFilter: _moodFilter,
      tagFilter: _tagFilter,
    );
    final settings = widget.controller.settings;
    final hasActiveFilters =
        _query.trim().isNotEmpty || _moodFilter != null || _tagFilter != null;
    final availableTags = widget.controller.tags;
    final listItems = _groupByMonth(filtered);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: Semantics(
            textField: true,
            label: 'Search journal entries',
            child: TextField(
              key: const ValueKey('journal-search-field'),
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search notes, tags, or dates...',
                prefixIcon: const Icon(Icons.search_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide(
                    color: colors.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide(color: colors.primary, width: 1.6),
                ),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        key: const ValueKey('journal-clear-search'),
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  key: const ValueKey('journal-filter-all'),
                  label: const Text('All'),
                  showCheckmark: false,
                  selected: _moodFilter == null,
                  onSelected: (_) => setState(() => _moodFilter = null),
                ),
              ),
              ...MoodLevel.values.map((level) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    key: ValueKey('journal-filter-${level.score}'),
                    avatar: MoodFaceAvatar(
                      level: level,
                      size: 18,
                      showHalo: false,
                    ),
                    label: Text(settings.labelFor(level)),
                    showCheckmark: false,
                    selected: _moodFilter == level.score,
                    onSelected: (_) {
                      setState(() {
                        _moodFilter = _moodFilter == level.score
                            ? null
                            : level.score;
                      });
                    },
                  ),
                );
              }),
            ],
          ),
        ),
        if (allEntries.isNotEmpty) ...[
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    key: const ValueKey('journal-tag-filter-all'),
                    label: const Text('All tags'),
                    showCheckmark: false,
                    selected: _tagFilter == null,
                    onSelected: (_) => setState(() => _tagFilter = null),
                  ),
                ),
                ...availableTags.map((tag) {
                  final selected = _tagFilter == tag.name;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      key: ValueKey('journal-tag-filter-${tag.name}'),
                      label: Text(tag.name),
                      showCheckmark: false,
                      selected: selected,
                      onSelected: (_) {
                        setState(() {
                          _tagFilter = selected ? null : tag.name;
                        });
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 4),
            child: Row(
              children: [
                Text(
                  hasActiveFilters
                      ? 'Showing ${filtered.length} of ${allEntries.length} entries'
                      : '${allEntries.length} ${allEntries.length == 1 ? 'entry' : 'entries'}',
                  key: const ValueKey('journal-result-count'),
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (hasActiveFilters) ...[
                  const Spacer(),
                  TextButton(
                    key: const ValueKey('journal-clear-all-filters'),
                    onPressed: _clearFilters,
                    child: const Text('Reset'),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 4),
        Expanded(
          child: allEntries.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    EmptyStateCard(
                      icon: Icons.book_outlined,
                      title: 'No journal entries yet',
                      message:
                          'Your daily check-ins and reflections will appear here once you log your first day.',
                      actionLabel: 'Check in now',
                      onAction: widget.onNewCheckInTap,
                    ),
                  ],
                )
              : filtered.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    EmptyStateCard(
                      icon: Icons.search_off_rounded,
                      title: 'No matching entries',
                      message:
                          'Try a different search phrase or clear your mood filter.',
                      actionLabel: 'Clear filters',
                      onAction: _clearFilters,
                    ),
                  ],
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: listItems.length,
                  itemBuilder: (context, index) {
                    final item = listItems[index];
                    if (item.monthLabel != null) {
                      return Padding(
                        padding: EdgeInsets.fromLTRB(
                          4,
                          index == 0 ? 4 : 14,
                          4,
                          8,
                        ),
                        child: Row(
                          children: [
                            Text(
                              item.monthLabel!,
                              style: textTheme.titleSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${item.count} ${item.count == 1 ? 'entry' : 'entries'}',
                              style: textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final entry = item.entry!;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: EntryCard(
                        key: ValueKey('journal-entry-${entry.dateKey}'),
                        entry: entry,
                        settings: settings,
                        now: widget.controller.now,
                        onTap: () => widget.onEntryTap(entry),
                        onCopyTap: () => _copyEntry(context, entry),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _JournalListItem {
  const _JournalListItem.header({
    required this.monthLabel,
    required this.count,
  }) : entry = null;

  const _JournalListItem.entry(this.entry)
    : monthLabel = null,
      count = 0;

  final String? monthLabel;
  final int count;
  final MoodEntry? entry;
}
