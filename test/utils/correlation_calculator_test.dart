import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/utils/correlation_calculator.dart';

MoodEntry _entry(String dateKey, int mood, List<String> tags) {
  final dt = DateTime.parse(dateKey);
  return MoodEntry(
    dateKey: dateKey,
    mood: mood,
    tags: tags,
    createdAt: dt,
    updatedAt: dt,
  );
}

void main() {
  group('CorrelationCalculator', () {
    test('tagFrequencies returns empty list for empty entries', () {
      expect(CorrelationCalculator.tagFrequencies(const []), isEmpty);
    });

    test('tagFrequencies deduplicates tags per entry and sorts by count', () {
      final entries = [
        _entry('2026-11-23', 4, ['Work', 'Work', 'Exercise']),
        _entry('2026-11-24', 5, ['Exercise', 'Sleep']),
        _entry('2026-11-25', 3, ['Work', 'Sleep']),
      ];
      final freqs = CorrelationCalculator.tagFrequencies(entries);
      expect(freqs.map((f) => f.tag).toList(), ['Exercise', 'Sleep', 'Work']);
      expect(freqs.first.count, 2);
      expect(freqs.first.percentage, closeTo(66.67, 0.1));
    });

    test('tagCorrelations compares days with tag vs without tag', () {
      final entries = [
        _entry('2026-11-22', 5, ['Exercise']),
        _entry('2026-11-23', 4, ['Exercise', 'Work']),
        _entry('2026-11-24', 2, ['Work']),
        _entry('2026-11-25', 2, []),
      ];
      final correlations = CorrelationCalculator.tagCorrelations(entries);
      final exercise = correlations.firstWhere((c) => c.tag == 'Exercise');
      expect(exercise.withTagAverage, 4.5);
      expect(exercise.withoutTagAverage, 2.0);
      expect(exercise.delta, 2.5);
      expect(exercise.withTagCount, 2);
      expect(exercise.withoutTagCount, 2);
      expect(exercise.isPositive, isTrue);
    });

    test('tagCorrelations skips tags present on every single entry', () {
      final entries = [
        _entry('2026-11-24', 4, ['Work']),
        _entry('2026-11-25', 5, ['Work', 'Sleep']),
      ];
      final correlations = CorrelationCalculator.tagCorrelations(entries);
      expect(correlations.any((c) => c.tag == 'Work'), isFalse);
      expect(correlations.single.tag, 'Sleep');
      expect(correlations.single.delta, 1.0);
    });
  });
}
