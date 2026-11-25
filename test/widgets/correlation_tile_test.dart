import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/mood_stats.dart';
import 'package:moodlog/widgets/correlation_tile.dart';

void main() {
  group('CorrelationTile', () {
    testWidgets('formats positive and negative tag deltas', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                CorrelationTile(
                  correlation: TagCorrelation(
                    tag: 'Exercise',
                    withTagAverage: 4.5,
                    withoutTagAverage: 3.1,
                    delta: 1.4,
                    withTagCount: 4,
                    withoutTagCount: 5,
                  ),
                ),
                CorrelationTile(
                  correlation: TagCorrelation(
                    tag: 'Overtime',
                    withTagAverage: 2.0,
                    withoutTagAverage: 3.5,
                    delta: -1.5,
                    withTagCount: 2,
                    withoutTagCount: 7,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Exercise'), findsOneWidget);
      expect(find.text('+1.40'), findsOneWidget);
      expect(find.text('Overtime'), findsOneWidget);
      expect(find.text('-1.50'), findsOneWidget);
    });
  });
}
