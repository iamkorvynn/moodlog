import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/utils/export_formatter.dart';

void main() {
  final ts = DateTime(2026, 11, 25, 19, 0);

  group('ExportFormatter edge cases', () {
    test('toPlainTextJournal handles empty entry list cleanly', () {
      final text = ExportFormatter.toPlainTextJournal(
        entries: const [],
        settings: AppSettings(),
      );
      expect(text, contains('MoodLog Journal'));
      expect(text, contains('No entries logged yet.'));
    });

    test('toPlainTextJournal orders multiple entries newest-first with dividers', () {
      final entries = [
        MoodEntry(
          dateKey: '2026-11-22',
          mood: 2,
          note: 'Tired Sunday.',
          createdAt: ts,
          updatedAt: ts,
        ),
        MoodEntry(
          dateKey: '2026-11-25',
          mood: 5,
          note: 'Energized Wednesday.',
          tags: const ['Exercise'],
          createdAt: ts,
          updatedAt: ts,
        ),
      ];
      final text = ExportFormatter.toPlainTextJournal(
        entries: entries,
        settings: AppSettings(moodLabels: {5: 'Peak'}),
      );
      expect(text, contains('MoodLog Journal (2 entries)'));
      expect(text, contains('2026-11-25 — Peak (5/5)'));
      expect(text, contains('---'));
      expect(
        text.indexOf('2026-11-25') < text.indexOf('2026-11-22'),
        isTrue,
      );
    });

    test('entryToPlainText omits Tags and blank notes cleanly', () {
      final entry = MoodEntry(
        dateKey: '2026-11-25',
        mood: 3,
        note: '   ',
        createdAt: ts,
        updatedAt: ts,
      );
      final text = ExportFormatter.entryToPlainText(entry, AppSettings());
      expect(text, '2026-11-25 — Okay (3/5)');
    });

    test('toPrettyJson escapes quotes and newlines inside journal notes', () {
      final entry = MoodEntry(
        dateKey: '2026-11-25',
        mood: 4,
        note: 'Line 1\n"Quoted" reflection',
        createdAt: ts,
        updatedAt: ts,
      );
      final jsonStr = ExportFormatter.toPrettyJson(
        entries: [entry],
        settings: AppSettings(),
        exportedAt: ts,
      );
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      expect(
        (decoded['entries'] as List).first['note'],
        'Line 1\n"Quoted" reflection',
      );
    });

    test('formatTimeOfDay clamps negative and oversized hour/minute inputs', () {
      expect(ExportFormatter.formatTimeOfDay(-1, -5), '12:00 AM');
      expect(ExportFormatter.formatTimeOfDay(25, 75), '11:59 PM');
      expect(ExportFormatter.formatTimeOfDay(13, 0), '1:00 PM');
    });
  });
}
