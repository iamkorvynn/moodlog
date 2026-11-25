import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/mood_tag.dart';
import 'package:moodlog/widgets/tag_chip_selector.dart';

void main() {
  group('TagChipSelector edge cases', () {
    testWidgets('hides custom tag button when onAddCustomTag is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TagChipSelector(
              availableTags: MoodTag.defaults(),
              selectedTags: const ['work'], // case-insensitive match
              onToggleTag: (_) {},
            ),
          ),
        ),
      );

      expect(find.byKey(const ValueKey('add-custom-tag-button')), findsNothing);
      final chip = tester.widget<FilterChip>(
        find.byKey(const ValueKey('tag-chip-Work')),
      );
      expect(chip.selected, isTrue);
    });

    testWidgets('canceling custom tag dialog does not invoke callback', (
      tester,
    ) async {
      var called = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TagChipSelector(
              availableTags: MoodTag.defaults(),
              selectedTags: const [],
              onToggleTag: (_) {},
              onAddCustomTag: (_) async => called = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('add-custom-tag-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(called, isFalse);
    });
  });
}
