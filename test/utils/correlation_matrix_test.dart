import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/models/mood_tag.dart';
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
  group('CorrelationCalculator default tag matrix', () {
    final entries = [
      _e('2026-11-20', 5, ['Exercise', 'Sleep', 'Friends']),
      _e('2026-11-21', 4, ['Family', 'Health']),
      _e('2026-11-22', 2, ['Work']),
      _e('2026-11-23', 3, ['Work', 'Sleep']),
      _e('2026-11-24', 5, ['Exercise', 'Friends']),
      _e('2026-11-25', 4, ['Health', 'Family']),
    ];

    for (final tagName in MoodTag.defaultTagNames) {
      test('computes frequency and correlation for default tag $tagName', () {
        final freqs = CorrelationCalculator.tagFrequencies(entries);
        final corrs = CorrelationCalculator.tagCorrelations(entries);

        final freq = freqs.firstWhere((f) => f.tag == tagName);
        final corr = corrs.firstWhere((c) => c.tag == tagName);
        expect(freq.count, 2);
        expect(corr.withTagCount, 2);
        expect(corr.withoutTagCount, 4);
      });
    }
  });
}
