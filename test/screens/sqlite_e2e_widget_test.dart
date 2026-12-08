import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/main.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/services/sqflite_mood_repository.dart';
import 'package:moodlog/state/mood_controller.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  testWidgets('MoodLogApp integrates end-to-end with real SQLite FFI', (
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

    await tester.runAsync(() async {
      await controller.load();
    });

    await tester.pumpWidget(MoodLogApp(controller: controller));
    await tester.pump();

    expect(find.text('Not checked in yet'), findsOneWidget);

    await tester.runAsync(() async {
      await controller.saveCheckIn(
        date: DateTime(2026, 11, 25),
        mood: 5,
        note: 'Persisted in real SQLite',
        tags: ['Health'],
      );
    });
    await tester.pump();

    expect(find.text('Today is checked in'), findsOneWidget);
    expect(find.text('Persisted in real SQLite'), findsWidgets);

    await tester.tap(find.text('Journal'));
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('journal-result-count'))).data,
      '1 entry',
    );
    expect(find.text('November 2026'), findsOneWidget);

    await tester.runAsync(() async {
      await repo.close();
    });
    await tester.pump();
  });
}
