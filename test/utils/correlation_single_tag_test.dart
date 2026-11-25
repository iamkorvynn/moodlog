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
  test('CorrelationCalculator computes exact averages for shared and unshared tags', () {
    final entries = [
      _e('2026-11-21', 5, ['Sleep', 'Friends']),
      _e('2026-11-22', 5, ['Sleep']),
      _e('2026-11-23', 3, ['Work']),
      _e('2026-11-24', 1, ['Work']),
    ];

    final corrs = CorrelationCalculator.tagCorrelations(entries);
    final sleep = corrs.firstWhere((c) => c.tag == 'Sleep');
    expect(sleep.withTagAverage, 5.0);
    expect(sleep.withoutTagAverage, 2.0);
    expect(sleep.delta, 3.0);
  });
}
