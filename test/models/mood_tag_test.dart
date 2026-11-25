import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_tag.dart';

void main() {
  final ts = DateTime(2026, 11, 25, 8, 0);

  group('MoodTag', () {
    test('provides 6 default tag names', () {
      expect(MoodTag.defaultTagNames, [
        'Work',
        'Family',
        'Health',
        'Friends',
        'Sleep',
        'Exercise',
      ]);
      final defaults = MoodTag.defaults(createdAt: ts);
      expect(defaults.length, 6);
      expect(defaults.every((t) => t.isDefault), isTrue);
      expect(defaults.first.createdAt, ts);
    });

    test('toMap and fromMap round-trip accurately', () {
      final tag = MoodTag(
        id: 3,
        name: 'Reading',
        isDefault: false,
        createdAt: ts,
      );
      final map = tag.toMap();
      final decoded = MoodTag.fromMap(map);
      expect(decoded, tag);
      expect(decoded.hashCode, tag.hashCode);
    });

    test('copyWith updates selected properties', () {
      final tag = MoodTag(name: 'Walk', isDefault: false, createdAt: ts);
      final updated = tag.copyWith(id: 9, name: 'Morning Walk', isDefault: true);
      expect(updated.id, 9);
      expect(updated.name, 'Morning Walk');
      expect(updated.isDefault, isTrue);
      expect(updated.createdAt, ts);
    });
  });
}
