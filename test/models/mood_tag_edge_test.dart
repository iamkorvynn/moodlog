import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_tag.dart';

void main() {
  final ts = DateTime(2026, 11, 25, 10, 0);

  group('MoodTag edge cases', () {
    test('toMap omits id when null and includes it when set', () {
      final unsaved = MoodTag(name: 'Walk', createdAt: ts);
      final saved = unsaved.copyWith(id: 42);
      expect(unsaved.toMap().containsKey('id'), isFalse);
      expect(saved.toMap()['id'], 42);
      expect(unsaved.toMap()['is_default'], 0);
    });

    test('fromMap interprets is_default 1 as true and missing/0 as false', () {
      final def = MoodTag.fromMap({
        'id': 1,
        'name': 'Work',
        'is_default': 1,
        'created_at': ts.toIso8601String(),
      });
      final custom = MoodTag.fromMap({
        'id': 2,
        'name': 'Tea',
        'is_default': null,
        'created_at': ts.toIso8601String(),
      });
      expect(def.isDefault, isTrue);
      expect(custom.isDefault, isFalse);
    });

    test('equality distinguishes different names, ids, and default flags', () {
      final a = MoodTag(id: 1, name: 'Work', isDefault: true, createdAt: ts);
      final b = MoodTag(id: 1, name: 'Work', isDefault: true, createdAt: ts);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == a.copyWith(name: 'Home'), isFalse);
      expect(a == a.copyWith(isDefault: false), isFalse);
      expect(a == a.copyWith(id: 2), isFalse);
    });

    test('defaults list is unmodifiable and starts with Work', () {
      final list = MoodTag.defaults(createdAt: ts);
      expect(list.first.name, 'Work');
      expect(list.last.name, 'Exercise');
      expect(() => list.add(MoodTag(name: 'X', createdAt: ts)), throwsUnsupportedError);
    });
  });
}
