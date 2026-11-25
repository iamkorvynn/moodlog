import '../models/mood_entry.dart';
import '../models/mood_stats.dart';

/// Computes tag frequencies and mood correlations (with tag vs without tag).
class CorrelationCalculator {
  CorrelationCalculator._();

  /// Returns tag usage frequencies sorted by highest count, then alphabetically.
  static List<TagFrequency> tagFrequencies(List<MoodEntry> entries) {
    if (entries.isEmpty) return const [];
    final counts = <String, int>{};
    for (final entry in entries) {
      for (final tag in entry.tags.toSet()) {
        final trimmed = tag.trim();
        if (trimmed.isEmpty) continue;
        counts[trimmed] = (counts[trimmed] ?? 0) + 1;
      }
    }

    final total = entries.length;
    final result = counts.entries
        .map(
          (e) => TagFrequency(
            tag: e.key,
            count: e.value,
            percentage: (e.value / total) * 100,
          ),
        )
        .toList();

    result.sort((a, b) {
      final cmp = b.count.compareTo(a.count);
      return cmp != 0 ? cmp : a.tag.compareTo(b.tag);
    });
    return result;
  }

  /// Compares average mood on entries containing each tag vs entries without it.
  ///
  /// Only tags that appear on at least one entry AND have at least one entry
  /// without them can produce a meaningful comparison.
  static List<TagCorrelation> tagCorrelations(List<MoodEntry> entries) {
    if (entries.length < 2) return const [];
    final allTags = <String>{};
    for (final entry in entries) {
      for (final tag in entry.tags) {
        final trimmed = tag.trim();
        if (trimmed.isNotEmpty) allTags.add(trimmed);
      }
    }

    final correlations = <TagCorrelation>[];
    for (final tag in allTags) {
      var withSum = 0;
      var withCount = 0;
      var withoutSum = 0;
      var withoutCount = 0;

      for (final entry in entries) {
        final hasTag = entry.tags.any((t) => t.trim() == tag);
        if (hasTag) {
          withSum += entry.mood;
          withCount++;
        } else {
          withoutSum += entry.mood;
          withoutCount++;
        }
      }

      if (withCount == 0 || withoutCount == 0) continue;
      final withAvg = withSum / withCount;
      final withoutAvg = withoutSum / withoutCount;
      correlations.add(
        TagCorrelation(
          tag: tag,
          withTagAverage: withAvg,
          withoutTagAverage: withoutAvg,
          delta: withAvg - withoutAvg,
          withTagCount: withCount,
          withoutTagCount: withoutCount,
        ),
      );
    }

    correlations.sort((a, b) {
      final absCmp = b.delta.abs().compareTo(a.delta.abs());
      return absCmp != 0 ? absCmp : a.tag.compareTo(b.tag);
    });
    return correlations;
  }
}
