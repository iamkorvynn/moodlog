import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_level.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  group('MoodController matrix tests', () {
    for (final score in [1, 2, 3, 4, 5]) {
      test('saves and retrieves mood $score entry with matching todayEntry', () async {
        final clock = DateTime(2026, 11, 25, 19, 0);
        final controller = MoodController(
          repository: InMemoryMoodRepository(),
          notificationService: NoopNotificationService(),
          clock: () => clock,
        );
        await controller.load();

        await controller.saveCheckIn(
          date: clock,
          mood: score,
          note: 'Feeling ${MoodLevel.fromScore(score).defaultLabel}',
          tags: ['Health'],
        );

        expect(controller.todayEntry?.mood, score);
        expect(controller.streakInfo.currentStreak, 1);
        expect(controller.recentEntries().length, 1);
      });
    }

    for (final pref in AppThemePreference.values) {
      test('persists theme preference ${pref.label} across controller reload', () async {
        final repo = InMemoryMoodRepository();
        final c1 = MoodController(
          repository: repo,
          notificationService: NoopNotificationService(),
        );
        await c1.load();
        await c1.updateThemePreference(pref);

        final c2 = MoodController(
          repository: repo,
          notificationService: NoopNotificationService(),
        );
        await c2.load();
        expect(c2.settings.themePreference, pref);
      });
    }
  });
}
