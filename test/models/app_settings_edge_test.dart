import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_level.dart';

void main() {
  group('AppSettings edge cases', () {
    test('default constructor preserves all 5 default mood labels', () {
      final settings = AppSettings();
      for (final level in MoodLevel.values) {
        expect(settings.labelFor(level), level.defaultLabel);
      }
    });

    test('partial custom moodLabels preserves remaining default labels', () {
      final settings = AppSettings(moodLabels: {1: 'Rough', 5: 'Stellar'});
      expect(settings.labelFor(MoodLevel.awful), 'Rough');
      expect(settings.labelFor(MoodLevel.low), 'Low');
      expect(settings.labelFor(MoodLevel.okay), 'Okay');
      expect(settings.labelFor(MoodLevel.good), 'Good');
      expect(settings.labelFor(MoodLevel.great), 'Stellar');
    });

    test('fromJson handles missing or null fields with safe defaults', () {
      final restored = AppSettings.fromJson(const {});
      expect(restored.reminderEnabled, isTrue);
      expect(restored.reminderHour, 21);
      expect(restored.reminderMinute, 0);
      expect(restored.themePreference, AppThemePreference.system);
      expect(restored.moodLabels, MoodLevel.defaultLabels);
    });

    test('fromJson ignores non-numeric mood label keys', () {
      final restored = AppSettings.fromJson({
        'moodLabels': {'abc': 'Ignored', '2': 'Tired'},
      });
      expect(restored.labelFor(MoodLevel.low), 'Tired');
      expect(restored.moodLabels.length, 5);
    });

    test('copyWith updates each field without mutating original', () {
      final initial = AppSettings();
      final updated = initial.copyWith(
        reminderEnabled: false,
        reminderHour: 7,
        reminderMinute: 45,
        themePreference: AppThemePreference.light,
        moodLabels: {3: 'Balanced'},
      );
      expect(initial.reminderEnabled, isTrue);
      expect(updated.reminderEnabled, isFalse);
      expect(updated.reminderTime, const TimeOfDay(hour: 7, minute: 45));
      expect(updated.themePreference, AppThemePreference.light);
      expect(updated.labelFor(MoodLevel.okay), 'Balanced');
    });

    test('equality and hashCode reflect theme, time, and label changes', () {
      final a = AppSettings(reminderHour: 20, reminderMinute: 15);
      final b = AppSettings(reminderHour: 20, reminderMinute: 15);
      final c = a.copyWith(themePreference: AppThemePreference.dark);
      final d = a.copyWith(moodLabels: {5: 'Peak'});
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == c, isFalse);
      expect(a == d, isFalse);
    });

    test('AppThemePreference.fromStorage resolves all modes and fallback', () {
      expect(AppThemePreference.fromStorage('system'), AppThemePreference.system);
      expect(AppThemePreference.fromStorage('light'), AppThemePreference.light);
      expect(AppThemePreference.fromStorage('dark'), AppThemePreference.dark);
      expect(AppThemePreference.fromStorage(null), AppThemePreference.system);
      expect(AppThemePreference.fromStorage('sepia'), AppThemePreference.system);
    });
  });
}
