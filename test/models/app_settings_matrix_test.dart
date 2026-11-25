import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_level.dart';

void main() {
  group('AppSettings matrix tests', () {
    for (final pref in AppThemePreference.values) {
      test('round-trips theme preference ${pref.storageKey}', () {
        final settings = AppSettings(themePreference: pref);
        final restored = AppSettings.fromJson(settings.toJson());
        expect(restored.themePreference, pref);
        expect(restored.themePreference.toThemeMode(), pref.toThemeMode());
      });
    }

    for (final hour in [0, 6, 12, 18, 21, 23]) {
      for (final minute in [0, 15, 30, 45]) {
        test('persists reminder time $hour:$minute accurately', () {
          final settings = AppSettings(reminderHour: hour, reminderMinute: minute);
          final restored = AppSettings.fromJson(settings.toJson());
          expect(restored.reminderHour, hour);
          expect(restored.reminderMinute, minute);
        });
      }
    }

    for (final level in MoodLevel.values) {
      test('custom label override works for mood level ${level.score}', () {
        final settings = AppSettings(moodLabels: {level.score: 'Custom${level.score}'});
        expect(settings.labelFor(level), 'Custom${level.score}');
        expect(settings.toString(), contains('AppSettings('));
      });
    }
  });
}
