import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/utils/correlation_calculator.dart';

MoodEntry _e(String key, int mood, List<String> tags) {
  final d = DateTime.parse(key);
  return MoodEntry(
    dateKey: key,
    mood: mood,
    tags: tags,
    createdAt: d,
    updatedAt: d,
  );
}

void main() {
  group('CorrelationCalculator symmetry and multi-tag tests', () {
    test('complementary tags produce exact opposite mood deltas', () {
      final entries = [
        _e('2026-11-22', 5, ['Rest']),
        _e('2026-11-23', 5, ['Rest']),
        _e('2026-11-24', 2, ['Stress']),
        _e('2026-11-25', 2, ['Stress']),
      ];
      final corrs = CorrelationCalculator.tagCorrelations(entries);
      final rest = corrs.firstWhere((c) => c.tag == 'Rest');
      final stress = corrs.firstWhere((c) => c.tag == 'Stress');
      expect(rest.delta, 3.0);
      expect(stress.delta, -3.0);
    });

    test('frequency percentages sum to >100 when entries carry multiple tags', () {
      final entries = [
        _e('2026-11-24', 4, ['Work', 'Sleep', 'Health']),
        _e('2026-11-25', 5, ['Work', 'Exercise']),
      ];
      final freqs = CorrelationCalculator.tagFrequencies(entries);
      expect(freqs.first.tag, 'Work');
      expect(freqs.first.percentage, 100.0);
      expect(freqs.length, 4);
    });
  });
}
