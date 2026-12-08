import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/mood_level.dart';
import 'mood_face_avatar.dart';

/// Displays a mood's circular face, adaptive color, and active label in a soft pill.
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
        padding: EdgeInsets.fromLTRB(
          compact ? 6 : 7,
          compact ? 4 : 5,
          compact ? 11 : 13,
          compact ? 4 : 5,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.36)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            MoodFaceAvatar(
              level: level,
              size: compact ? 20 : 24,
              showHalo: false,
            ),
            const SizedBox(width: 7),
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
