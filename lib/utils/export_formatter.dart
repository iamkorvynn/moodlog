import 'dart:convert';

import '../models/app_settings.dart';
import '../models/mood_entry.dart';
import '../models/mood_level.dart';

/// Formats MoodLog entries and settings for local backup/export.
class ExportFormatter {
  ExportFormatter._();

  /// Encodes entries and settings into pretty-printed JSON.
  static String toPrettyJson({
    required List<MoodEntry> entries,
    required AppSettings settings,
    DateTime? exportedAt,
  }) {
    final sorted = List<MoodEntry>.from(entries)
      ..sort((a, b) => b.dateKey.compareTo(a.dateKey));

    final payload = {
      'app': 'MoodLog',
      'version': 1,
      'exportedAt': (exportedAt ?? DateTime.now()).toIso8601String(),
      'entryCount': sorted.length,
      'settings': settings.toJson(),
      'entries': sorted.map((e) => e.toJson()).toList(growable: false),
    };

    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(payload);
  }

  /// Formats a 24-hour [hour]/[minute] pair into `h:mm AM/PM`.
  static String formatTimeOfDay(int hour, int minute) {
    final safeHour = hour.clamp(0, 23);
    final safeMinute = minute.clamp(0, 59);
    final period = safeHour >= 12 ? 'PM' : 'AM';
    final hour12 = safeHour % 12 == 0 ? 12 : safeHour % 12;
    final minuteStr = safeMinute.toString().padLeft(2, '0');
    return '$hour12:$minuteStr $period';
  }

  /// Formats a single entry as a concise plain-text shareable summary.
  static String entryToPlainText(MoodEntry entry, AppSettings settings) {
    final level = MoodLevel.fromScore(entry.mood);
    final label = settings.labelFor(level);
    final buffer = StringBuffer()
      ..writeln('${entry.dateKey} — $label (${entry.mood}/5)');
    if (entry.tags.isNotEmpty) {
      buffer.writeln('Tags: ${entry.tags.join(', ')}');
    }
    if (entry.hasNote) {
      buffer.writeln(entry.note.trim());
    }
    return buffer.toString().trimRight();
  }

  /// Formats all [entries] into a readable plain-text journal sorted newest-first.
  static String toPlainTextJournal({
    required List<MoodEntry> entries,
    required AppSettings settings,
  }) {
    if (entries.isEmpty) {
      return 'MoodLog Journal\n\nNo entries logged yet.';
    }
    final sorted = List<MoodEntry>.from(entries)
      ..sort((a, b) => b.dateKey.compareTo(a.dateKey));
    final sections = sorted.map((e) => entryToPlainText(e, settings));
    return 'MoodLog Journal (${sorted.length} entries)\n\n${sections.join('\n\n---\n\n')}';
  }

  /// Formats all [entries] as a clean Markdown journal document.
  static String toMarkdownJournal({
    required List<MoodEntry> entries,
    required AppSettings settings,
  }) {
    if (entries.isEmpty) {
      return '# MoodLog Journal\n\n_No entries logged yet._';
    }
    final sorted = List<MoodEntry>.from(entries)
      ..sort((a, b) => b.dateKey.compareTo(a.dateKey));
    final buffer = StringBuffer()
      ..writeln('# MoodLog Journal (${sorted.length} entries)')
      ..writeln();
    for (final entry in sorted) {
      final label = settings.labelFor(MoodLevel.fromScore(entry.mood));
      buffer.writeln('## ${entry.dateKey} — $label (${entry.mood}/5)');
      if (entry.tags.isNotEmpty) {
        buffer.writeln('**Tags:** ${entry.tags.join(', ')}');
      }
      if (entry.hasNote) {
        buffer.writeln();
        buffer.writeln(entry.note.trim());
      }
      buffer.writeln();
    }
    return buffer.toString().trimRight();
  }
}
