import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/mood_level.dart';

/// Displays a mood's distinct icon, adaptive color, and active label.
class MoodBadge extends StatelessWidget {
  const MoodBadge({
    super.key,
    required this.moodScore,
    required this.settings,
    this.compact = false,
  });

  final int moodScore;
  final AppSettings settings;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final level = MoodLevel.fromScore(moodScore);
    final brightness = Theme.of(context).brightness;
    final color = level.colorFor(brightness);
    final label = settings.labelFor(level);

    return Semantics(
      excludeSemantics: true,
      label: 'Mood: $label',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 12,
          vertical: compact ? 5 : 7,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(level.icon, size: compact ? 16 : 18, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
