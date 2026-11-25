import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/mood_entry.dart';
import '../models/mood_stats.dart';
import '../models/mood_tag.dart';
import '../services/mood_repository.dart';
import '../services/notification_service.dart';
import '../utils/date_utils.dart';
import '../utils/export_formatter.dart';
import '../utils/stats_calculator.dart';

/// Application state controller coordinating persistence, analytics, and reminders.
class MoodController extends ChangeNotifier {
  MoodController({
    required this._repository,
    required this._notificationService,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final MoodRepository _repository;
  final NotificationService _notificationService;
  final DateTime Function() _clock;

  List<MoodEntry> _entries = const [];
  List<MoodTag> _tags = const [];
  AppSettings _settings = AppSettings();
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;

  List<MoodEntry> get entries => _entries;
  List<MoodTag> get tags => _tags;
  AppSettings get settings => _settings;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get errorMessage => _errorMessage;

  DateTime get now => _clock();
  String get todayKey => MoodDateUtils.formatDateKey(now);

  MoodEntry? get todayEntry => entryForDate(now);

  MoodEntry? entryForDate(DateTime date) {
    final key = MoodDateUtils.formatDateKey(date);
    for (final entry in _entries) {
      if (entry.dateKey == key) return entry;
    }
    return null;
  }

  List<MoodEntry> recentEntries({int limit = 5}) {
    if (_entries.length <= limit) return _entries;
    return _entries.sublist(0, limit);
  }

  StreakInfo get streakInfo => StatsCalculator.streaks(_entries, now: now);

  TrendStats get trendStats => StatsCalculator.trends(_entries, now: now);

  List<DailyMoodPoint> moodSeries(int days) =>
      StatsCalculator.series(_entries, days, now: now);

  List<WeekdayAverage> get weekdayAverages =>
      StatsCalculator.weekdays(_entries);

  List<TagFrequency> get tagFrequencies =>
      StatsCalculator.tagFrequencies(_entries);

  List<TagCorrelation> get tagCorrelations =>
      StatsCalculator.tagCorrelations(_entries);

  List<MoodEntry> filterEntries({
    String query = '',
    int? moodFilter,
    String? tagFilter,
  }) {
    return filterMoodEntries(
      _entries,
      settings: _settings,
      query: query,
      moodFilter: moodFilter,
      tagFilter: tagFilter,
    );
  }

  /// Initializes storage & notifications and loads persisted state.
  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.init();
      await _notificationService.init();
      _entries = await _repository.getAllEntries();
      _tags = await _repository.getTags();
      _settings = await _repository.getSettings();
      _isInitialized = true;
    } catch (err) {
      _errorMessage = err.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Creates or updates the check-in for [date] (one entry per calendar day).
  Future<MoodEntry> saveCheckIn({
    required DateTime date,
    required int mood,
    String note = '',
    List<String> tags = const [],
  }) async {
    final currentTime = now;
    final dateKey = MoodDateUtils.formatDateKey(date);
    final existing = await _repository.getEntryByDate(dateKey);

    final entry = MoodEntry(
      id: existing?.id,
      dateKey: dateKey,
      mood: mood.clamp(1, 5),
      note: note.trim(),
      tags: List<String>.unmodifiable(
        tags.map((t) => t.trim()).where((t) => t.isNotEmpty).toSet(),
      ),
      createdAt: existing?.createdAt ?? currentTime,
      updatedAt: currentTime,
    );

    final saved = await _repository.upsertEntry(entry);
    _entries = await _repository.getAllEntries();
    notifyListeners();
    return saved;
  }

  /// Deletes the check-in for [dateKey], if present.
  Future<void> deleteEntry(String dateKey) async {
    await _repository.deleteEntryByDate(dateKey);
    _entries = await _repository.getAllEntries();
    notifyListeners();
  }

  /// Adds a new custom tag and refreshes tag state.
  Future<MoodTag> addCustomTag(String name) async {
    final tag = await _repository.addTag(name, now: now);
    _tags = await _repository.getTags();
    notifyListeners();
    return tag;
  }

  /// Deletes a custom tag (default tags remain protected).
  Future<void> deleteCustomTag(String name) async {
    await _repository.deleteCustomTag(name);
    _tags = await _repository.getTags();
    notifyListeners();
  }

  /// Updates reminder enabled status and time, syncing the notification schedule.
  Future<bool> updateReminder({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    var granted = true;
    if (enabled) {
      granted = await _notificationService.requestPermissions();
      if (granted) {
        await _notificationService.scheduleDailyReminder(
          hour: hour,
          minute: minute,
        );
      }
    } else {
      await _notificationService.cancelDailyReminder();
    }

    _settings = _settings.copyWith(
      reminderEnabled: enabled && granted,
      reminderHour: hour,
      reminderMinute: minute,
    );
    await _repository.saveSettings(_settings);
    notifyListeners();
    return granted;
  }

  /// Triggers an immediate test reminder notification.
  Future<void> sendTestReminder() async {
    await _notificationService.requestPermissions();
    await _notificationService.showTestNotification();
  }

  /// Updates the custom label for a mood level [score] (1..5).
  Future<void> updateMoodLabel(int score, String label) async {
    final nextLabels = Map<int, String>.from(_settings.moodLabels);
    final trimmed = label.trim();
    if (trimmed.isEmpty) {
      nextLabels.remove(score);
    } else {
      nextLabels[score] = trimmed;
    }
    _settings = _settings.copyWith(moodLabels: nextLabels);
    await _repository.saveSettings(_settings);
    notifyListeners();
  }

  /// Resets all 1..5 mood labels back to defaults.
  Future<void> resetMoodLabels() async {
    _settings = _settings.copyWith(moodLabels: const {});
    await _repository.saveSettings(_settings);
    notifyListeners();
  }

  /// Updates light/dark/system theme preference.
  Future<void> updateThemePreference(AppThemePreference preference) async {
    _settings = _settings.copyWith(themePreference: preference);
    await _repository.saveSettings(_settings);
    notifyListeners();
  }

  /// Exports all entries and settings as pretty-printed JSON.
  String exportJson() {
    return ExportFormatter.toPrettyJson(
      entries: _entries,
      settings: _settings,
      exportedAt: now,
    );
  }

  /// Exports all entries as readable plain text.
  String exportPlainText() {
    return ExportFormatter.toPlainTextJournal(
      entries: _entries,
      settings: _settings,
    );
  }

  /// Clears all entries, custom tags, and resets settings and notifications.
  Future<void> clearAllData() async {
    await _repository.clearAllData();
    await _notificationService.cancelDailyReminder();
    _entries = await _repository.getAllEntries();
    _tags = await _repository.getTags();
    _settings = await _repository.getSettings();
    notifyListeners();
  }
}
