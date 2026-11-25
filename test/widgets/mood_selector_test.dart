import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_level.dart';
import 'package:moodlog/widgets/mood_selector.dart';

void main() {
  group('MoodSelector', () {
    testWidgets('renders all 5 mood levels and notifies on tap', (tester) async {
      int? selected = 3;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return MoodSelector(
                  selectedMood: selected,
                  settings: AppSettings(),
                  onSelect: (score) => setState(() => selected = score),
                );
              },
            ),
          ),
        ),
      );

      for (final level in MoodLevel.values) {
        expect(find.text(level.defaultLabel), findsOneWidget);
        expect(find.byIcon(level.icon), findsOneWidget);
      }

      await tester.tap(find.byKey(const ValueKey('mood-option-5')));
      await tester.pump();
      expect(selected, 5);
    });

    testWidgets('displays custom mood labels when configured', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoodSelector(
              selectedMood: 1,
              settings: AppSettings(moodLabels: {1: 'Drained'}),
              onSelect: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Drained'), findsOneWidget);
    });
  });
}
