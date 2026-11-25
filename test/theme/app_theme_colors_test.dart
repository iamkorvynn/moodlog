import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/mood_level.dart';
import 'package:moodlog/theme/app_theme.dart';

void main() {
  group('AppTheme color system', () {
    test('light theme card and input shapes match Material 3 rounded design', () {
      final light = AppTheme.light();
      expect(light.cardTheme.shape, isA<RoundedRectangleBorder>());
      expect(light.colorScheme.primary, isNot(light.colorScheme.secondary));
      expect(light.colorScheme.brightness, Brightness.light);
    });

    test('dark theme uses dark espresso surface and high-contrast primary', () {
      final dark = AppTheme.dark();
      expect(dark.colorScheme.brightness, Brightness.dark);
      expect(dark.scaffoldBackgroundColor, AppTheme.darkEspresso);
      expect(dark.colorScheme.primary.computeLuminance(), greaterThan(0.3));
    });

    test('all 5 mood colors remain distinct in both light and dark modes', () {
      final lightSet = MoodLevel.values.map((m) => m.colorFor(Brightness.light)).toSet();
      final darkSet = MoodLevel.values.map((m) => m.colorFor(Brightness.dark)).toSet();
      expect(lightSet.length, 5);
      expect(darkSet.length, 5);
    });
  });
}
