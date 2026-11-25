/// A selectable activity or context tag attached to mood check-ins.
class MoodTag {
  const MoodTag({
    this.id,
    required this.name,
    this.isDefault = false,
    required this.createdAt,
  });

  /// Database row ID, null before persistence.
  final int? id;

  /// Display name of the tag.
  final String name;

  /// True for built-in starter tags that cannot be accidentally removed.
  final bool isDefault;

  /// Creation timestamp.
  final DateTime createdAt;

  /// Starter tag names provided out of the box (no fake mood data).
  static const List<String> defaultTagNames = [
    'Work',
    'Family',
    'Health',
    'Friends',
    'Sleep',
    'Exercise',
  ];

  /// Builds the initial list of default [MoodTag] records.
  static List<MoodTag> defaults({DateTime? createdAt}) {
    final ts = createdAt ?? DateTime(2026, 11, 25);
    return defaultTagNames
        .map((name) => MoodTag(name: name, isDefault: true, createdAt: ts))
        .toList(growable: false);
  }

  MoodTag copyWith({
    int? id,
    String? name,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return MoodTag(
      id: id ?? this.id,
      name: name ?? this.name,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'is_default': isDefault ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory MoodTag.fromMap(Map<String, Object?> map) {
    return MoodTag(
      id: map['id'] as int?,
      name: map['name'] as String,
      isDefault: (map['is_default'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MoodTag &&
        other.id == id &&
        other.name == name &&
        other.isDefault == isDefault &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(id, name, isDefault, createdAt);

  @override
  String toString() => 'MoodTag(name: $name, isDefault: $isDefault)';
}
