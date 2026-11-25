import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/main.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  group('MoodLogApp responsive viewport & theme integration', () {
    for (final size in [const Size(360, 740), const Size(840, 900)]) {
      testWidgets('renders Dashboard cleanly at viewport ${size.width.toInt()}x${size.height.toInt()}', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final controller = MoodController(
          repository: InMemoryMoodRepository(),
          notificationService: NoopNotificationService(),
          clock: () => DateTime(2026, 11, 25, 20, 0),
        );
        await controller.load();
        await controller.saveCheckIn(
          date: DateTime(2026, 11, 25),
          mood: 4,
          note: 'Responsive check',
          tags: ['Sleep'],
        );

        await tester.pumpWidget(MoodLogApp(controller: controller));
        await tester.pump();

        expect(find.text('Today is checked in'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('switches MaterialApp themeMode between light and dark dynamically', (
      tester,
    ) async {
      final controller = MoodController(
        repository: InMemoryMoodRepository(),
        notificationService: NoopNotificationService(),
        clock: () => DateTime(2026, 11, 25, 20, 0),
      );
      await controller.load();

      await tester.pumpWidget(MoodLogApp(controller: controller));
      await tester.pump();

      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.system,
      );

      await controller.updateThemePreference(AppThemePreference.dark);
      await tester.pump();
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );

      await controller.updateThemePreference(AppThemePreference.light);
      await tester.pump();
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.light,
      );
    });
  });
}
