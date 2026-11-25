import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/main.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  testWidgets('MoodLogApp boots empty and displays Dashboard', (tester) async {
    final controller = MoodController(
      repository: InMemoryMoodRepository(),
      notificationService: NoopNotificationService(),
      clock: () => DateTime(2026, 11, 25, 19, 0),
    );
    await controller.load();

    await tester.pumpWidget(MoodLogApp(controller: controller));
    await tester.pump();

    expect(find.text('MoodLog'), findsOneWidget);
    expect(find.text('Not checked in yet'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Your mood log starts here'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Your mood log starts here'), findsOneWidget);
  });
}
