import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/main.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/services/sqflite_mood_repository.dart';
import 'package:moodlog/state/mood_controller.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  testWidgets('Full SQLite FFI lifecycle: empty boot -> check-in -> edit -> clear', (
    tester,
  ) async {
    final repo = SqfliteMoodRepository(
      databaseFactory: databaseFactoryFfi,
      dbPath: inMemoryDatabasePath,
    );
    final controller = MoodController(
      repository: repo,
      notificationService: NoopNotificationService(),
      clock: () => DateTime(2026, 11, 25, 20, 0),
    );

    await tester.runAsync(() => controller.load());
    await tester.pumpWidget(MoodLogApp(controller: controller));
    await tester.pump();

    expect(find.text('Not checked in yet'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Your mood log starts here'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Your mood log starts here'), findsOneWidget);

    await tester.runAsync(
      () => controller.saveCheckIn(
        date: DateTime(2026, 11, 25),
        mood: 4,
        note: 'First entry',
        tags: ['Work'],
      ),
    );
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Today is checked in'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Today is checked in'), findsOneWidget);

    await tester.runAsync(
      () => controller.saveCheckIn(
        date: DateTime(2026, 11, 25),
        mood: 5,
        note: 'Updated entry',
        tags: ['Exercise'],
      ),
    );
    await tester.pump();
    expect(find.text('Updated entry'), findsWidgets);

    await tester.tap(find.text('Patterns'));
    await tester.pump();
    expect(find.text('November 2026'), findsOneWidget);

    await tester.runAsync(() => controller.clearAllData());
    await tester.pump();
    expect(controller.entries, isEmpty);

    await tester.runAsync(() => repo.close());
    await tester.pump();
  });
}
