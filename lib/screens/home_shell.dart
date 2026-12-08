import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/mood_entry.dart';
import '../models/mood_level.dart';
import '../state/mood_controller.dart';
import '../widgets/mood_face_avatar.dart';
import 'check_in_screen.dart';
import 'dashboard_screen.dart';
import 'journal_screen.dart';
import 'patterns_screen.dart';
import 'settings_screen.dart';

/// Main Material 3 navigation shell hosting Dashboard, Journal, Patterns, and Settings.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.controller,
  });

  final MoodController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static final DateFormat _headerDateFormat = DateFormat('EEE, MMM d');
  int _selectedIndex = 0;

  static const List<String> _titles = [
    'MoodLog',
    'Journal',
    'Patterns',
    'Settings',
  ];

  Future<void> _openCheckIn({DateTime? date, int? initialMood}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CheckInScreen(
          controller: widget.controller,
          initialDate: date,
          initialMood: initialMood,
        ),
      ),
    );
    if (saved == true && mounted) {
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(content: Text('Check-in saved.')),
      );
    }
  }

  void _openEntry(MoodEntry entry) {
    _openCheckIn(date: entry.date);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        if (!widget.controller.isInitialized && widget.controller.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final colors = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;

        final pages = [
          DashboardScreen(
            controller: widget.controller,
            onCheckInTap: () => _openCheckIn(),
            onEditEntryTap: _openEntry,
            onViewAllJournal: () => setState(() => _selectedIndex = 1),
            onQuickMoodTap: (mood) => _openCheckIn(initialMood: mood),
          ),
          JournalScreen(
            controller: widget.controller,
            onEntryTap: _openEntry,
            onNewCheckInTap: () => _openCheckIn(),
          ),
          PatternsScreen(
            controller: widget.controller,
            onDaySelected: (date) => _openCheckIn(date: date),
          ),
          SettingsScreen(controller: widget.controller),
        ];

        final showFab = _selectedIndex != 3;

        return Scaffold(
          appBar: AppBar(
            title: _selectedIndex == 0
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const MoodFaceAvatar(
                        level: MoodLevel.good,
                        size: 30,
                        showHalo: true,
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          _titles[0],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  )
                : Text(
                    _titles[_selectedIndex],
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
            actions: [
              if (_selectedIndex == 0)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: colors.outlineVariant.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      _headerDateFormat.format(widget.controller.now),
                      style: textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          body: SafeArea(
            child: IndexedStack(
              index: _selectedIndex,
              children: pages,
            ),
          ),
          floatingActionButton: showFab
              ? FloatingActionButton.extended(
                  key: const ValueKey('home-checkin-fab'),
                  tooltip: widget.controller.todayEntry != null
                      ? 'Edit today’s mood check-in'
                      : 'Log today’s mood check-in',
                  onPressed: () => _openCheckIn(),
                  icon: Icon(
                    widget.controller.todayEntry != null
                        ? Icons.edit_note_rounded
                        : Icons.add_reaction_rounded,
                  ),
                  label: Text(
                    widget.controller.todayEntry != null
                        ? 'Edit Today'
                        : 'Check In',
                  ),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
            destinations: const [
              NavigationDestination(
                key: ValueKey('nav-dashboard'),
                icon: Icon(Icons.today_outlined),
                selectedIcon: Icon(Icons.today_rounded),
                label: 'Dashboard',
              ),
              NavigationDestination(
                key: ValueKey('nav-journal'),
                icon: Icon(Icons.book_outlined),
                selectedIcon: Icon(Icons.book_rounded),
                label: 'Journal',
              ),
              NavigationDestination(
                key: ValueKey('nav-patterns'),
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights_rounded),
                label: 'Patterns',
              ),
              NavigationDestination(
                key: ValueKey('nav-settings'),
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings_rounded),
                label: 'Settings',
              ),
            ],
          ),
        );
      },
    );
  }
}
