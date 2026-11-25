import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/utils/export_formatter.dart';

void main() {
  group('ExportFormatter', () {
    test('toPrettyJson exports empty entries cleanly without fake data', () {
      final jsonStr = ExportFormatter.toPrettyJson(
        entries: const [],
        settings: AppSettings(),
        exportedAt: DateTime(2026, 11, 25, 10, 0),
      );
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      expect(decoded['app'], 'MoodLog');
      expect(decoded['entryCount'], 0);
      expect(decoded['entries'], isEmpty);
    });

    test('toPrettyJson sorts entries newest-first and includes settings', () {
      final ts = DateTime(2026, 11, 25, 9, 0);
      final entries = [
        MoodEntry(
          dateKey: '2026-11-23',
          mood: 3,
          note: 'Steady day',
          tags: const ['Work'],
          createdAt: ts,
          updatedAt: ts,
        ),
        MoodEntry(
          dateKey: '2026-11-25',
          mood: 5,
          note: 'Great run',
          tags: const ['Exercise'],
          createdAt: ts,
          updatedAt: ts,
        ),
      ];

      final jsonStr = ExportFormatter.toPrettyJson(
        entries: entries,
        settings: AppSettings(moodLabels: {5: 'Amazing'}),
        exportedAt: ts,
      );
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      final exportedEntries = decoded['entries'] as List<dynamic>;
      expect(decoded['entryCount'], 2);
      expect((exportedEntries.first as Map)['dateKey'], '2026-11-25');
      expect((exportedEntries.last as Map)['dateKey'], '2026-11-23');
      expect((decoded['settings'] as Map)['moodLabels']['5'], 'Amazing');
    });

    test('formatTimeOfDay renders 12-hour AM/PM strings accurately', () {
      expect(ExportFormatter.formatTimeOfDay(0, 5), '12:05 AM');
      expect(ExportFormatter.formatTimeOfDay(9, 30), '9:30 AM');
      expect(ExportFormatter.formatTimeOfDay(12, 0), '12:00 PM');
      expect(ExportFormatter.formatTimeOfDay(21, 0), '9:00 PM');
      expect(ExportFormatter.formatTimeOfDay(23, 59), '11:59 PM');
    });

    test('entryToPlainText includes mood label, tags, and note', () {
      final ts = DateTime(2026, 11, 25, 20, 0);
      final entry = MoodEntry(
        dateKey: '2026-11-25',
        mood: 4,
        note: 'Quiet evening walk.',
        tags: const ['Health', 'Exercise'],
        createdAt: ts,
        updatedAt: ts,
      );
      final text = ExportFormatter.entryToPlainText(entry, AppSettings());
      expect(text, contains('2026-11-25 — Good (4/5)'));
      expect(text, contains('Tags: Health, Exercise'));
      expect(text, contains('Quiet evening walk.'));
    });
  });
}
