import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/mood_level.dart';

/// Interactive 1-5 mood scale picker with distinct icons, colors, and labels.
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
    final brightness = Theme.of(context).brightness;

    return Row(
      children: MoodLevel.values.map((level) {
        final isSelected = selectedMood == level.score;
        final color = level.colorFor(brightness);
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
                borderRadius: BorderRadius.circular(16),
                onTap: () => onSelect(level.score),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? color.withValues(alpha: 0.22)
                        : Theme.of(context).colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? color
                          : Theme.of(
                              context,
                            ).colorScheme.outlineVariant.withValues(alpha: 0.4),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        level.icon,
                        size: 28,
                        color: isSelected
                            ? color
                            : color.withValues(alpha: 0.72),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? color
                              : Theme.of(context).colorScheme.onSurfaceVariant,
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
