import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/widgets/mood_selector.dart';

void main() {
  testWidgets('MoodSelector renders cleanly with null selectedMood', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MoodSelector(
            selectedMood: null,
            settings: AppSettings(),
            onSelect: (_) {},
          ),
        ),
      ),
    );

    for (var i = 1; i <= 5; i++) {
      expect(find.byKey(ValueKey('mood-option-$i')), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
}
