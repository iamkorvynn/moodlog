import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/screens/settings_screen.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  testWidgets('SettingsScreen opens Markdown export dialog with formatted entries', (
    tester,
  ) async {
    final now = DateTime(2026, 11, 25, 20, 0);
    final controller = MoodController(
      repository: InMemoryMoodRepository(),
      notificationService: NoopNotificationService(),
      clock: () => now,
    );
    await controller.load();
    await controller.saveCheckIn(
      date: now,
      mood: 5,
      note: 'Markdown journal entry',
      tags: ['Health'],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SettingsScreen(controller: controller)),
      ),
    );

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('export-markdown-tile')),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('export-markdown-tile')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('export-markdown-tile')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('export-markdown-preview')), findsOneWidget);
    expect(find.textContaining('# MoodLog Journal (1 entries)'), findsOneWidget);
    expect(find.textContaining('## 2026-11-25 — Great (5/5)'), findsOneWidget);
  });
}
