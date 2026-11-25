import '../models/app_settings.dart';
import '../models/mood_entry.dart';
import '../models/mood_level.dart';
import '../models/mood_tag.dart';

/// Persistence contract for local MoodLog entries, tags, and settings.
abstract class MoodRepository {
  /// Opens storage and ensures schema and default tags exist.
  Future<void> init();

  /// Returns all mood entries ordered newest-first by `dateKey`.
  Future<List<MoodEntry>> getAllEntries();

  /// Returns the entry for [dateKey] (`YYYY-MM-DD`), or null if none exists.
  Future<MoodEntry?> getEntryByDate(String dateKey);

  /// Searches entries by optional text query, mood score, and tag name.
  Future<List<MoodEntry>> searchEntries({
    String query = '',
    int? moodFilter,
    String? tagFilter,
  });

  /// Inserts or replaces the single entry for [entry.dateKey].
  Future<MoodEntry> upsertEntry(MoodEntry entry);

  /// Deletes the entry for [dateKey], if present.
  Future<void> deleteEntryByDate(String dateKey);

  /// Returns all available tags (default and custom).
  Future<List<MoodTag>> getTags();

  /// Adds a custom tag (or returns the existing tag case-insensitively).
  Future<MoodTag> addTag(String name, {DateTime? now});

  /// Deletes a custom tag by name; default tags are preserved.
  Future<void> deleteCustomTag(String name);

  /// Loads user settings, returning defaults when unset.
  Future<AppSettings> getSettings();

  /// Persists user settings locally.
  Future<void> saveSettings(AppSettings settings);

  /// Clears all logged entries, custom tags, and resets settings to defaults.
  Future<void> clearAllData();

  /// Releases underlying storage resources.
  Future<void> close();
}

/// Shared search/filter predicate used across repository implementations.
List<MoodEntry> filterMoodEntries(
  List<MoodEntry> entries, {
  required AppSettings settings,
  String query = '',
  int? moodFilter,
  String? tagFilter,
}) {
  final normalizedQuery = query.trim().toLowerCase();
  return entries.where((entry) {
    if (moodFilter != null && entry.mood != moodFilter) {
      return false;
    }
    if (tagFilter != null &&
        tagFilter.isNotEmpty &&
        !entry.tags.any((t) => t.toLowerCase() == tagFilter.toLowerCase())) {
      return false;
    }
    if (normalizedQuery.isEmpty) {
      return true;
    }
    final label = settings.labelFor(MoodLevel.fromScore(entry.mood));
    final matchesNote = entry.note.toLowerCase().contains(normalizedQuery);
    final matchesDate = entry.dateKey.toLowerCase().contains(normalizedQuery);
    final matchesLabel = label.toLowerCase().contains(normalizedQuery);
    final matchesTag = entry.tags.any(
      (tag) => tag.toLowerCase().contains(normalizedQuery),
    );
    return matchesNote || matchesDate || matchesLabel || matchesTag;
  }).toList(growable: false);
}
