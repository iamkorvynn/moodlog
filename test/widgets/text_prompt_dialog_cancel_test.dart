import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/widgets/text_prompt_dialog.dart';

void main() {
  testWidgets('TextPromptDialog returns null when Cancel is pressed', (
    tester,
  ) async {
    String? result = 'unchanged';
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await TextPromptDialog.show(
                  context,
                  title: 'Add Tag',
                  labelText: 'Tag',
                  confirmLabel: 'Add',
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
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(result, isNull);
  });
}
