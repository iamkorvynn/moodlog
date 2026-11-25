import 'package:material_ui/material_ui.dart';

import '../models/mood_tag.dart';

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
    final controller = TextEditingController();
    final created = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Custom Tag'),
          content: TextField(
            key: const ValueKey('custom-tag-input'),
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            maxLength: 24,
            decoration: const InputDecoration(
              hintText: 'e.g., Reading, Meditation, Commute',
              labelText: 'Tag name',
            ),
            onSubmitted: (value) =>
                Navigator.of(dialogContext).pop(value.trim()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const ValueKey('confirm-add-tag'),
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text.trim()),
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
    controller.dispose();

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
