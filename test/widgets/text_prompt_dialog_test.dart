import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/widgets/text_prompt_dialog.dart';

void main() {
  group('TextPromptDialog', () {
    testWidgets('returns trimmed text on confirm without controller disposal errors', (
      tester,
    ) async {
      String? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  result = await TextPromptDialog.show(
                    context,
                    title: 'Edit Name',
                    labelText: 'Name',
                    confirmLabel: 'Save',
                    initialValue: 'Old',
                    inputKey: const ValueKey('prompt-input'),
                    confirmKey: const ValueKey('prompt-confirm'),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('prompt-input')),
        '  New Name  ',
      );
      await tester.tap(find.byKey(const ValueKey('prompt-confirm')));
      await tester.pumpAndSettle();

      expect(result, 'New Name');
    });
  });
}
