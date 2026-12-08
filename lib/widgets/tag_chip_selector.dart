import 'package:material_ui/material_ui.dart';

import '../models/mood_tag.dart';
import 'text_prompt_dialog.dart';

/// Selectable wrap of pill-shaped mood tags with an action to add custom tags.
class TagChipSelector extends StatelessWidget {
  const TagChipSelector({
    super.key,
    required this.availableTags,
    required this.selectedTags,
    required this.onToggleTag,
    this.onAddCustomTag,
  });

  final List<MoodTag> availableTags;
  final List<String> selectedTags;
  final ValueChanged<String> onToggleTag;
  final Future<void> Function(String name)? onAddCustomTag;

  Future<void> _promptNewTag(BuildContext context) async {
    final created = await TextPromptDialog.show(
      context,
      title: 'Add Custom Tag',
      labelText: 'Tag name',
      confirmLabel: 'Add',
      hintText: 'e.g., Reading, Meditation, Commute',
      textCapitalization: TextCapitalization.words,
      inputKey: const ValueKey('custom-tag-input'),
      confirmKey: const ValueKey('confirm-add-tag'),
    );

    if (created != null && created.isNotEmpty && onAddCustomTag != null) {
      await onAddCustomTag!(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selectedLower = selectedTags.map((t) => t.toLowerCase()).toSet();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ...availableTags.map((tag) {
          final isSelected = selectedLower.contains(tag.name.toLowerCase());
          return FilterChip(
            key: ValueKey('tag-chip-${tag.name}'),
            label: Text(
              tag.name,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? colors.primary : colors.onSurfaceVariant,
              ),
            ),
            selected: isSelected,
            showCheckmark: false,
            backgroundColor: colors.surfaceContainerLow,
            selectedColor: colors.primaryContainer.withValues(alpha: 0.85),
            side: BorderSide(
              color: isSelected
                  ? colors.primary.withValues(alpha: 0.4)
                  : colors.outlineVariant.withValues(alpha: 0.5),
            ),
            shape: const StadiumBorder(),
            onSelected: (_) => onToggleTag(tag.name),
          );
        }),
        if (onAddCustomTag != null)
          ActionChip(
            key: const ValueKey('add-custom-tag-button'),
            avatar: Icon(Icons.add_rounded, size: 18, color: colors.primary),
            label: Text(
              'Custom tag',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: colors.primary,
              ),
            ),
            backgroundColor: colors.surfaceContainerLow,
            side: BorderSide(
              color: colors.primary.withValues(alpha: 0.35),
            ),
            shape: const StadiumBorder(),
            onPressed: () => _promptNewTag(context),
          ),
      ],
    );
  }
}
