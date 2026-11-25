import 'package:material_ui/material_ui.dart';

import '../models/mood_tag.dart';
import 'text_prompt_dialog.dart';

/// Selectable wrap of mood tags with an action to add custom tags.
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
    final selectedLower = selectedTags.map((t) => t.toLowerCase()).toSet();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ...availableTags.map((tag) {
          final isSelected = selectedLower.contains(tag.name.toLowerCase());
          return FilterChip(
            key: ValueKey('tag-chip-${tag.name}'),
            label: Text(tag.name),
            selected: isSelected,
            onSelected: (_) => onToggleTag(tag.name),
          );
        }),
        if (onAddCustomTag != null)
          ActionChip(
            key: const ValueKey('add-custom-tag-button'),
            avatar: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Custom tag'),
            onPressed: () => _promptNewTag(context),
          ),
      ],
    );
  }
}
