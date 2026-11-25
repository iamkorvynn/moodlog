import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/app_settings.dart';
import '../models/mood_entry.dart';
import '../models/mood_tag.dart';
import 'mood_repository.dart';

/// SQLite-backed local [MoodRepository] using `sqflite`.
///
/// Starts completely empty of mood entries (only default tags are seeded).
class SqfliteMoodRepository implements MoodRepository {
  SqfliteMoodRepository({
    DatabaseFactory? databaseFactory,
    String? dbPath,
  }) : _databaseFactory = databaseFactory,
       _customDbPath = dbPath;

  static const String databaseName = 'moodlog.db';
  static const int databaseVersion = 1;
  static const String _settingsRowKey = 'app_settings';

  final DatabaseFactory? _databaseFactory;
  final String? _customDbPath;
  Database? _db;

  Database get _database {
    final db = _db;
    if (db == null) {
      throw StateError('SqfliteMoodRepository.init() must be called first');
    }
    return db;
  }

  @override
  Future<void> init() async {
    if (_db != null) return;
    final factory = _databaseFactory ?? databaseFactory;
    final path =
        _customDbPath ?? p.join(await factory.getDatabasesPath(), databaseName);

    _db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: databaseVersion,
        onCreate: (db, version) async {
          await _createSchema(db);
          await _seedDefaultTags(db);
        },
        onOpen: (db) async {
          await _createSchema(db);
          await _seedDefaultTags(db);
        },
      ),
    );
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS mood_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date_key TEXT NOT NULL UNIQUE,
        mood INTEGER NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        tags_json TEXT NOT NULL DEFAULT '[]',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_mood_entries_date_key
      ON mood_entries(date_key DESC)
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS tags (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE COLLATE NOCASE,
        is_default INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> _seedDefaultTags(Database db) async {
    final batch = db.batch();
    for (final tag in MoodTag.defaults()) {
      batch.insert(
        'tags',
        tag.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<List<MoodEntry>> getAllEntries() async {
    await init();
    final rows = await _database.query(
      'mood_entries',
      orderBy: 'date_key DESC',
    );
    return rows.map(MoodEntry.fromMap).toList(growable: false);
  }

  @override
  Future<MoodEntry?> getEntryByDate(String dateKey) async {
    await init();
    final rows = await _database.query(
      'mood_entries',
      where: 'date_key = ?',
      whereArgs: [dateKey],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return MoodEntry.fromMap(rows.first);
  }

  @override
  Future<List<MoodEntry>> searchEntries({
    String query = '',
    int? moodFilter,
    String? tagFilter,
  }) async {
    final all = await getAllEntries();
    final settings = await getSettings();
    return filterMoodEntries(
      all,
      settings: settings,
      query: query,
      moodFilter: moodFilter,
      tagFilter: tagFilter,
    );
  }

  @override
  Future<MoodEntry> upsertEntry(MoodEntry entry) async {
    await init();
    final existing = await getEntryByDate(entry.dateKey);
    if (existing != null) {
      final updated = entry.copyWith(
        id: existing.id,
        createdAt: existing.createdAt,
      );
      await _database.update(
        'mood_entries',
        updated.toMap(),
        where: 'date_key = ?',
        whereArgs: [entry.dateKey],
      );
      return updated;
    }

    final map = entry.copyWith(clearId: true).toMap();
    final id = await _database.insert('mood_entries', map);
    return entry.copyWith(id: id);
  }

  @override
  Future<void> deleteEntryByDate(String dateKey) async {
    await init();
    await _database.delete(
      'mood_entries',
      where: 'date_key = ?',
      whereArgs: [dateKey],
    );
  }

  @override
  Future<List<MoodTag>> getTags() async {
    await init();
    final rows = await _database.query(
      'tags',
      orderBy: 'is_default DESC, id ASC',
    );
    return rows.map(MoodTag.fromMap).toList(growable: false);
  }

  @override
  Future<MoodTag> addTag(String name, {DateTime? now}) async {
    await init();
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Tag name cannot be empty');
    }
    final existing = await _database.query(
      'tags',
      where: 'LOWER(name) = LOWER(?)',
      whereArgs: [trimmed],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      return MoodTag.fromMap(existing.first);
    }

    final tag = MoodTag(
      name: trimmed,
      isDefault: false,
      createdAt: now ?? DateTime.now(),
    );
    final id = await _database.insert('tags', tag.toMap());
    return tag.copyWith(id: id);
  }

  @override
  Future<void> deleteCustomTag(String name) async {
    await init();
    await _database.delete(
      'tags',
      where: 'is_default = 0 AND LOWER(name) = LOWER(?)',
      whereArgs: [name.trim()],
    );
  }

  @override
  Future<AppSettings> getSettings() async {
    await init();
    final rows = await _database.query(
      'settings',
      where: 'key = ?',
      whereArgs: [_settingsRowKey],
      limit: 1,
    );
    if (rows.isEmpty) {
      return AppSettings();
    }
    final raw = rows.first['value'] as String;
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return AppSettings.fromJson(decoded);
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await init();
    await _database.insert(
      'settings',
      {
        'key': _settingsRowKey,
        'value': jsonEncode(settings.toJson()),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> clearAllData() async {
    await init();
    await _database.transaction((txn) async {
      await txn.delete('mood_entries');
      await txn.delete('tags', where: 'is_default = 0');
      await txn.delete('settings');
    });
  }

  @override
  Future<void> close() async {
    final db = _db;
    _db = null;
    if (db != null && db.isOpen) {
      await db.close();
    }
  }
}
