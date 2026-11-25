import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('light theme configures Material 3 warm cream palette', () {
      final theme = AppTheme.light();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, AppTheme.warmCream);
      expect(theme.colorScheme.primary, isNotNull);
    });

    test('dark theme configures Material 3 warm espresso palette', () {
      final theme = AppTheme.dark();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AppTheme.darkEspresso);
      expect(theme.colorScheme.primary, isNotNull);
    });
  });
}
