import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_level.dart';

void main() {
  group('AppSettings', () {
    test('uses sensible evening default reminder at 9:00 PM', () {
      final settings = AppSettings();
      expect(settings.reminderEnabled, isTrue);
      expect(settings.reminderHour, 21);
      expect(settings.reminderMinute, 0);
      expect(settings.reminderTime, const TimeOfDay(hour: 21, minute: 0));
      expect(settings.themePreference, AppThemePreference.system);
      expect(settings.moodLabels, MoodLevel.defaultLabels);
    });

    test('labelFor uses custom label or falls back to default', () {
      final settings = AppSettings(moodLabels: {5: 'Radiant', 2: ''});
      expect(settings.labelFor(MoodLevel.great), 'Radiant');
      expect(settings.labelFor(MoodLevel.low), 'Low');
    });

    test('toJson and fromJson round-trip custom values', () {
      final settings = AppSettings(
        reminderEnabled: false,
        reminderHour: 20,
        reminderMinute: 45,
        moodLabels: {1: 'Drained', 5: 'Joyful'},
        themePreference: AppThemePreference.dark,
      );
      final decoded = AppSettings.fromJson(settings.toJson());
      expect(decoded, settings);
      expect(decoded.hashCode, settings.hashCode);
    });

    test('fromJson clamps out-of-range hour/minute and ignores bad labels', () {
      final decoded = AppSettings.fromJson({
        'reminderEnabled': true,
        'reminderHour': 32,
        'reminderMinute': -10,
        'moodLabels': {'0': 'Nope', '6': 'Nope', '3': '   ', '4': 'Calm'},
        'themePreference': 'unknown',
      });
      expect(decoded.reminderHour, 23);
      expect(decoded.reminderMinute, 0);
      expect(decoded.moodLabels[4], 'Calm');
      expect(decoded.moodLabels[3], 'Okay');
      expect(decoded.themePreference, AppThemePreference.system);
    });

    test('AppThemePreference converts to ThemeMode', () {
      expect(AppThemePreference.system.toThemeMode(), ThemeMode.system);
      expect(AppThemePreference.light.toThemeMode(), ThemeMode.light);
      expect(AppThemePreference.dark.toThemeMode(), ThemeMode.dark);
    });
  });
}
