import 'package:material_ui/material_ui.dart';

import '../models/mood_entry.dart';
import '../models/mood_level.dart';
import '../state/mood_controller.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/entry_card.dart';

/// Searchable journal history screen with mood filtering and tap-to-edit.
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
    });
  }

  @override
  Widget build(BuildContext context) {
    final allEntries = widget.controller.entries;
    final filtered = widget.controller.filterEntries(
      query: _query,
      moodFilter: _moodFilter,
    );
    final settings = widget.controller.settings;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            key: const ValueKey('journal-search-field'),
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search notes, tags, or dates...',
              prefixIcon: const Icon(Icons.search_rounded),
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
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  key: const ValueKey('journal-filter-all'),
                  label: const Text('All'),
                  selected: _moodFilter == null,
                  onSelected: (_) => setState(() => _moodFilter = null),
                ),
              ),
              ...MoodLevel.values.map((level) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    key: ValueKey('journal-filter-${level.score}'),
                    avatar: Icon(
                      level.icon,
                      size: 16,
                      color: level.colorFor(Theme.of(context).brightness),
                    ),
                    label: Text(settings.labelFor(level)),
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
        const SizedBox(height: 6),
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
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final entry = filtered[index];
                    return EntryCard(
                      key: ValueKey('journal-entry-${entry.dateKey}'),
                      entry: entry,
                      settings: settings,
                      now: widget.controller.now,
                      onTap: () => widget.onEntryTap(entry),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
