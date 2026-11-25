import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/mood_tag.dart';
import 'package:moodlog/widgets/tag_chip_selector.dart';

void main() {
  group('TagChipSelector', () {
    testWidgets('toggles tags and creates custom tag via dialog', (
      tester,
    ) async {
      final tags = MoodTag.defaults();
      final selected = <String>['Work'];
      String? addedTag;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return TagChipSelector(
                  availableTags: tags,
                  selectedTags: selected,
                  onToggleTag: (name) {
                    setState(() {
                      if (selected.contains(name)) {
                        selected.remove(name);
                      } else {
                        selected.add(name);
                      }
                    });
                  },
                  onAddCustomTag: (name) async {
                    addedTag = name;
                  },
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('tag-chip-Exercise')));
      await tester.pump();
      expect(selected, ['Work', 'Exercise']);

      await tester.tap(find.byKey(const ValueKey('add-custom-tag-button')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const ValueKey('custom-tag-input')),
        'Reading',
      );
      await tester.tap(find.byKey(const ValueKey('confirm-add-tag')));
      await tester.pump();

      expect(addedTag, 'Reading');
    });
  });
}
