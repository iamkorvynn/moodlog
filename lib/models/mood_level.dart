import 'package:material_ui/material_ui.dart';

/// Represents the 1-5 mood scale for daily check-ins.
enum MoodLevel {
  awful(
    score: 1,
    defaultLabel: 'Awful',
    description: 'Really tough day',
    icon: Icons.sentiment_very_dissatisfied_rounded,
    color: Color(0xFFD65A5A),
    darkColor: Color(0xFFE57373),
  ),
  low(
    score: 2,
    defaultLabel: 'Low',
    description: 'Feeling down or drained',
    icon: Icons.sentiment_dissatisfied_rounded,
    color: Color(0xFFE08E55),
    darkColor: Color(0xFFEDA472),
  ),
  okay(
    score: 3,
    defaultLabel: 'Okay',
    description: 'Steady and neutral',
    icon: Icons.sentiment_neutral_rounded,
    color: Color(0xFFE5B84B),
    darkColor: Color(0xFFF0CB69),
  ),
  good(
    score: 4,
    defaultLabel: 'Good',
    description: 'Warm and positive',
    icon: Icons.sentiment_satisfied_rounded,
    color: Color(0xFF6FB08B),
    darkColor: Color(0xFF88C9A4),
  ),
  great(
    score: 5,
    defaultLabel: 'Great',
    description: 'Energized and thriving',
    icon: Icons.sentiment_very_satisfied_rounded,
    color: Color(0xFF3E8E7E),
    darkColor: Color(0xFF5BB5A2),
  );

  const MoodLevel({
    required this.score,
    required this.defaultLabel,
    required this.description,
    required this.icon,
    required this.color,
    required this.darkColor,
  });

  /// Numeric score on the 1..5 scale.
  final int score;

  /// Default human-readable label.
  final String defaultLabel;

  /// Short supporting description shown on check-in cards.
  final String description;

  /// Distinct Material icon for this mood level.
  final IconData icon;

  /// Distinct light-mode accent color.
  final Color color;

  /// Distinct dark-mode accent color with comfortable contrast.
  final Color darkColor;

  /// Returns the default label map keyed by score 1..5.
  static Map<int, String> get defaultLabels => {
    for (final level in values) level.score: level.defaultLabel,
  };

  /// Resolves a [MoodLevel] from a numeric [score] (clamped to 1..5).
  static MoodLevel fromScore(int score) {
    final clamped = score.clamp(1, 5);
    return values.firstWhere((level) => level.score == clamped);
  }

  /// Resolves a [MoodLevel] from a rounded average score.
  static MoodLevel fromAverage(double average) {
    return fromScore(average.round());
  }

  /// Returns the adaptive color for the current [brightness].
  Color colorFor(Brightness brightness) {
    return brightness == Brightness.dark ? darkColor : color;
  }

  /// Returns the custom label if provided and non-empty, otherwise [defaultLabel].
  String labelWith(Map<int, String>? customLabels) {
    final custom = customLabels?[score]?.trim();
    if (custom != null && custom.isNotEmpty) {
      return custom;
    }
    return defaultLabel;
  }
}
