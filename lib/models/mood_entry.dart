import 'dart:convert';

/// A single daily mood check-in and optional journal reflection.
class MoodEntry {
  const MoodEntry({
    this.id,
    required this.dateKey,
    required this.mood,
    this.note = '',
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
  }) : assert(mood >= 1 && mood <= 5, 'Mood must be between 1 and 5');

  /// Database row ID, null before persistence.
  final int? id;

  /// Normalized local calendar date key in `YYYY-MM-DD` format.
  final String dateKey;

  /// Mood score on the 1..5 scale.
  final int mood;

  /// Optional short journal reflection.
  final String note;

  /// Optional list of associated tag names.
  final List<String> tags;

  /// Timestamp when the entry was first created.
  final DateTime createdAt;

  /// Timestamp when the entry was last modified.
  final DateTime updatedAt;

  /// Parses [dateKey] into a local midnight [DateTime].
  DateTime get date {
    final parts = dateKey.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid dateKey format: $dateKey');
    }
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Returns true when the entry includes a non-empty journal note.
  bool get hasNote => note.trim().isNotEmpty;

  /// Counts whitespace-delimited words in [note].
  int get wordCount {
    final trimmed = note.trim();
    if (trimmed.isEmpty) return 0;
    return trimmed.split(RegExp(r'\s+')).length;
  }

  /// Creates a copy with selectively replaced fields.
  MoodEntry copyWith({
    int? id,
    bool clearId = false,
    String? dateKey,
    int? mood,
    String? note,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MoodEntry(
      id: clearId ? null : (id ?? this.id),
      dateKey: dateKey ?? this.dateKey,
      mood: mood ?? this.mood,
      note: note ?? this.note,
      tags: tags != null ? List<String>.unmodifiable(tags) : this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Serializes this entry to a SQLite-compatible map.
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'date_key': dateKey,
      'mood': mood,
      'note': note,
      'tags_json': jsonEncode(tags),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Hydrates an entry from a SQLite row map.
  factory MoodEntry.fromMap(Map<String, Object?> map) {
    final rawTags = (map['tags_json'] as String?)?.trim() ?? '';
    List<String> tagList = const <String>[];
    if (rawTags.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawTags);
        if (decoded is List) {
          tagList = decoded
              .map((item) => item.toString())
              .toList(growable: false);
        }
      } on FormatException {
        tagList = const <String>[];
      }
    }

    return MoodEntry(
      id: map['id'] as int?,
      dateKey: map['date_key'] as String,
      mood: (map['mood'] as int).clamp(1, 5),
      note: map['note'] as String? ?? '',
      tags: List<String>.unmodifiable(tagList),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  /// Serializes this entry for JSON export.
  Map<String, Object?> toJson() {
    return {
      'dateKey': dateKey,
      'mood': mood,
      'note': note,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Hydrates an entry from an exported JSON object.
  factory MoodEntry.fromJson(Map<String, Object?> json) {
    final rawTags = json['tags'];
    final tagList = rawTags is List
        ? rawTags.map((item) => item.toString()).toList(growable: false)
        : const <String>[];

    return MoodEntry(
      dateKey: json['dateKey'] as String,
      mood: (json['mood'] as num).toInt().clamp(1, 5),
      note: json['note'] as String? ?? '',
      tags: List<String>.unmodifiable(tagList),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! MoodEntry) return false;
    if (id != other.id ||
        dateKey != other.dateKey ||
        mood != other.mood ||
        note != other.note ||
        createdAt != other.createdAt ||
        updatedAt != other.updatedAt ||
        tags.length != other.tags.length) {
      return false;
    }
    for (var i = 0; i < tags.length; i++) {
      if (tags[i] != other.tags[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    id,
    dateKey,
    mood,
    note,
    Object.hashAll(tags),
    createdAt,
    updatedAt,
  );

  @override
  String toString() =>
      'MoodEntry(dateKey: $dateKey, mood: $mood, tags: $tags, words: $wordCount)';
}
