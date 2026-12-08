import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/mood_level.dart';
import 'mood_face_avatar.dart';

/// Interactive 1-5 mood scale picker with circular faces, warm containers, and labels.
class MoodSelector extends StatelessWidget {
  const MoodSelector({
    super.key,
    required this.selectedMood,
    required this.onSelect,
    required this.settings,
  });

  final int? selectedMood;
  final ValueChanged<int> onSelect;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Row(
      children: MoodLevel.values.map((level) {
        final isSelected = selectedMood == level.score;
        final moodColor = level.colorFor(brightness);
        final label = settings.labelFor(level);

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Semantics(
              button: true,
              selected: isSelected,
              excludeSemantics: true,
              label: 'Mood ${level.score}: $label',
              child: InkWell(
                key: ValueKey('mood-option-${level.score}'),
                borderRadius: BorderRadius.circular(18),
                onTap: () => onSelect(level.score),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colors.primaryContainer.withValues(
                            alpha: isDark ? 0.55 : 0.72,
                          )
                        : colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected
                          ? colors.primary
                          : colors.outlineVariant.withValues(alpha: 0.45),
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: moodColor.withValues(alpha: 0.16),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedScale(
                        scale: isSelected ? 1.06 : 1.0,
                        duration: const Duration(milliseconds: 180),
                        child: MoodFaceAvatar(
                          level: level,
                          size: 42,
                          showHalo: true,
                          selected: isSelected || selectedMood == null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight:
                              isSelected ? FontWeight.w800 : FontWeight.w600,
                          color: isSelected
                              ? colors.primary
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(growable: false),
    );
  }
}
