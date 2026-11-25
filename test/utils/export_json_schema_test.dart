import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/utils/export_formatter.dart';

void main() {
  group('ExportFormatter JSON schema tests', () {
    test('JSON payload includes version 1, app name, entryCount, settings, and entries', () {
      final ts = DateTime(2026, 11, 25, 20, 0);
      final raw = ExportFormatter.toPrettyJson(
        entries: [
          MoodEntry(
            dateKey: '2026-11-25',
            mood: 4,
            note: 'Good day',
            tags: const ['Work', 'Health'],
            createdAt: ts,
            updatedAt: ts,
          ),
        ],
        settings: AppSettings(themePreference: AppThemePreference.dark),
        exportedAt: ts,
      );

      final map = jsonDecode(raw) as Map<String, dynamic>;
      expect(map.keys, containsAll(['app', 'version', 'exportedAt', 'entryCount', 'settings', 'entries']));
      expect(map['version'], 1);
      expect(map['exportedAt'], ts.toIso8601String());
      final restored = MoodEntry.fromJson(
        (map['entries'] as List).first as Map<String, dynamic>,
      );
      expect(restored.dateKey, '2026-11-25');
      expect(restored.tags, ['Work', 'Health']);
    });
  });
}
