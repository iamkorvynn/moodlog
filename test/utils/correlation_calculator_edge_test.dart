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
  group('CorrelationCalculator edge cases', () {
    test('ignores blank/whitespace tags in frequencies and correlations', () {
      final entries = [
        _e('2026-11-24', 4, [' ', 'Sleep']),
        _e('2026-11-25', 2, ['']),
      ];
      final freqs = CorrelationCalculator.tagFrequencies(entries);
      final corrs = CorrelationCalculator.tagCorrelations(entries);
      expect(freqs.length, 1);
      expect(freqs.single.tag, 'Sleep');
      expect(corrs.length, 1);
      expect(corrs.single.delta, 2.0);
    });

    test('returns empty correlations for fewer than 2 entries', () {
      expect(CorrelationCalculator.tagCorrelations(const []), isEmpty);
      expect(
        CorrelationCalculator.tagCorrelations([
          _e('2026-11-25', 5, ['Exercise']),
        ]),
        isEmpty,
      );
    });

    test('sorts correlations by absolute delta descending then alphabetically', () {
      final entries = [
        _e('2026-11-22', 5, ['Alpha', 'Gamma']),
        _e('2026-11-23', 1, ['Beta']),
        _e('2026-11-24', 3, []),
        _e('2026-11-25', 3, []),
      ];
      // Alpha: with=5, without=(1+3+3)/3=2.333 => delta=+2.667
      // Gamma: same => delta=+2.667
      // Beta: with=1, without=(5+3+3)/3=3.667 => delta=-2.667
      final corrs = CorrelationCalculator.tagCorrelations(entries);
      expect(corrs.map((c) => c.tag).toList(), ['Alpha', 'Beta', 'Gamma']);
      expect(corrs[1].isNegative, isTrue);
    });

    test('tagFrequencies breaks equal-count ties alphabetically', () {
      final entries = [
        _e('2026-11-24', 4, ['Work', 'Health']),
        _e('2026-11-25', 5, ['Friends', 'Exercise']),
      ];
      final freqs = CorrelationCalculator.tagFrequencies(entries);
      expect(
        freqs.map((f) => f.tag).toList(),
        ['Exercise', 'Friends', 'Health', 'Work'],
      );
    });
  });
}
