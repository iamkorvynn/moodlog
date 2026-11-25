import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/widgets/empty_state_card.dart';

void main() {
  group('EmptyStateCard', () {
    testWidgets('displays title, message, and triggers CTA button', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyStateCard(
              icon: Icons.wb_sunny_rounded,
              title: 'No check-ins yet',
              message: 'Start your mood log today.',
              actionLabel: 'Check in now',
              onAction: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('No check-ins yet'), findsOneWidget);
      expect(find.text('Start your mood log today.'), findsOneWidget);
      await tester.tap(find.text('Check in now'));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });
}
