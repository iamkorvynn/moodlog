import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/utils/export_formatter.dart';

void main() {
  final ts = DateTime(2026, 11, 25, 20, 0);

  group('ExportFormatter Markdown and AppSettings.isDefaultReminder', () {
    test('toMarkdownJournal formats empty state in Markdown', () {
      final md = ExportFormatter.toMarkdownJournal(
        entries: const [],
        settings: AppSettings(),
      );
      expect(md, '# MoodLog Journal\n\n_No entries logged yet._');
    });

    test('toMarkdownJournal renders headings, tags, and notes newest-first', () {
      final md = ExportFormatter.toMarkdownJournal(
        entries: [
          MoodEntry(
            dateKey: '2026-11-24',
            mood: 3,
            note: 'Quiet day',
            createdAt: ts,
            updatedAt: ts,
          ),
          MoodEntry(
            dateKey: '2026-11-25',
            mood: 5,
            note: 'Energized!',
            tags: const ['Exercise', 'Sleep'],
            createdAt: ts,
            updatedAt: ts,
          ),
        ],
        settings: AppSettings(),
      );
      expect(md, contains('# MoodLog Journal (2 entries)'));
      expect(md, contains('## 2026-11-25 — Great (5/5)'));
      expect(md, contains('**Tags:** Exercise, Sleep'));
      expect(md.indexOf('2026-11-25') < md.indexOf('2026-11-24'), isTrue);
    });

    test('AppSettings.isDefaultReminder detects 9:00 PM enabled default', () {
      expect(AppSettings().isDefaultReminder, isTrue);
      expect(AppSettings(reminderEnabled: false).isDefaultReminder, isFalse);
      expect(AppSettings(reminderHour: 20).isDefaultReminder, isFalse);
      expect(AppSettings(reminderMinute: 30).isDefaultReminder, isFalse);
    });
  });
}
