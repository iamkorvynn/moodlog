import '../models/app_settings.dart';
import '../models/mood_entry.dart';
import '../models/mood_tag.dart';
import 'mood_repository.dart';

/// In-memory [MoodRepository] implementation for fast tests and previews.
///
/// Starts completely empty of mood entries (no demo data).
class InMemoryMoodRepository implements MoodRepository {
  final Map<String, MoodEntry> _entriesByDate = {};
  final List<MoodTag> _tags = [];
  AppSettings _settings = AppSettings();
  int _nextEntryId = 1;
  int _nextTagId = 1;
  bool _initialized = false;

  @override
  Future<void> init() async {
    if (_initialized) return;
    _seedDefaultTags();
    _initialized = true;
  }

  void _seedDefaultTags() {
    if (_tags.isNotEmpty) return;
    for (final tag in MoodTag.defaults()) {
      _tags.add(tag.copyWith(id: _nextTagId++));
    }
  }

  @override
  Future<List<MoodEntry>> getAllEntries() async {
    final list = _entriesByDate.values.toList()
      ..sort((a, b) => b.dateKey.compareTo(a.dateKey));
    return List<MoodEntry>.unmodifiable(list);
  }

  @override
  Future<MoodEntry?> getEntryByDate(String dateKey) async {
    return _entriesByDate[dateKey];
  }

  @override
  Future<List<MoodEntry>> searchEntries({
    String query = '',
    int? moodFilter,
    String? tagFilter,
  }) async {
    final all = await getAllEntries();
    return filterMoodEntries(
      all,
      settings: _settings,
      query: query,
      moodFilter: moodFilter,
      tagFilter: tagFilter,
    );
  }

  @override
  Future<MoodEntry> upsertEntry(MoodEntry entry) async {
    final existing = _entriesByDate[entry.dateKey];
    final stored = existing != null
        ? entry.copyWith(
            id: existing.id,
            createdAt: existing.createdAt,
          )
        : entry.copyWith(id: entry.id ?? _nextEntryId++);
    _entriesByDate[entry.dateKey] = stored;
    return stored;
  }

  @override
  Future<void> deleteEntryByDate(String dateKey) async {
    _entriesByDate.remove(dateKey);
  }

  @override
  Future<List<MoodTag>> getTags() async {
    await init();
    return List<MoodTag>.unmodifiable(_tags);
  }

  @override
  Future<MoodTag> addTag(String name, {DateTime? now}) async {
    await init();
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Tag name cannot be empty');
    }
    for (final existing in _tags) {
      if (existing.name.toLowerCase() == trimmed.toLowerCase()) {
        return existing;
      }
    }
    final created = MoodTag(
      id: _nextTagId++,
      name: trimmed,
      isDefault: false,
      createdAt: now ?? DateTime.now(),
    );
    _tags.add(created);
    return created;
  }

  @override
  Future<void> deleteCustomTag(String name) async {
    await init();
    _tags.removeWhere(
      (tag) => !tag.isDefault && tag.name.toLowerCase() == name.toLowerCase(),
    );
  }

  @override
  Future<AppSettings> getSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }

  @override
  Future<void> clearAllData() async {
    _entriesByDate.clear();
    _tags.removeWhere((tag) => !tag.isDefault);
    _settings = AppSettings();
  }

  @override
  Future<void> close() async {}
}
