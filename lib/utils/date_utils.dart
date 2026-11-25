import 'package:intl/intl.dart';

/// Pure local-calendar date utilities for MoodLog.
class MoodDateUtils {
  MoodDateUtils._();

  static final DateFormat _shortMonthDayFormat = DateFormat('MMM d');
  static final DateFormat _fullDateFormat = DateFormat('EEE, MMM d, yyyy');
  static final DateFormat _monthYearFormat = DateFormat('MMMM yyyy');
  static final DateFormat _weekdayShortFormat = DateFormat('EEE');

  /// Normalizes a [DateTime] to local midnight.
  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Formats [dt] into canonical `YYYY-MM-DD` key.
  static String formatDateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses a `YYYY-MM-DD` [dateKey] into a local midnight [DateTime].
  static DateTime parseDateKey(String dateKey) {
    final parts = dateKey.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid dateKey format: $dateKey');
    }
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Returns true if [a] and [b] fall on the same local calendar day.
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Returns true if [dt] falls on the same calendar day as [now].
  static bool isToday(DateTime dt, {DateTime? now}) {
    return isSameDay(dt, now ?? DateTime.now());
  }

  /// Returns whole calendar days from [start] to [end] (DST-safe).
  static int daysBetween(DateTime start, DateTime end) {
    final utcStart = DateTime.utc(start.year, start.month, start.day);
    final utcEnd = DateTime.utc(end.year, end.month, end.day);
    return utcEnd.difference(utcStart).inDays;
  }

  /// Adds [days] calendar days without DST hour drift.
  static DateTime addDays(DateTime dt, int days) {
    return DateTime(dt.year, dt.month, dt.day + days);
  }

  /// Returns the first day of the month for [dt].
  static DateTime startOfMonth(DateTime dt) => DateTime(dt.year, dt.month, 1);

  /// Returns the number of days in [year]/[month].
  static int daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  /// Returns ordered `YYYY-MM-DD` keys for the trailing [days] window ending on [anchor].
  static List<String> trailingDateKeys(int days, {DateTime? anchor}) {
    if (days <= 0) return const [];
    final end = dateOnly(anchor ?? DateTime.now());
    return List<String>.generate(days, (index) {
      final offset = days - 1 - index;
      return formatDateKey(addDays(end, -offset));
    }, growable: false);
  }

  /// Returns short date like `Nov 25`.
  static String shortDateLabel(DateTime dt) => _shortMonthDayFormat.format(dt);

  /// Returns full date like `Wed, Nov 25, 2026`.
  static String fullDateLabel(DateTime dt) => _fullDateFormat.format(dt);

  /// Returns month header like `November 2026`.
  static String monthYearLabel(DateTime dt) => _monthYearFormat.format(dt);

  /// Returns 3-letter weekday abbreviation (`Mon`, `Tue`, ...).
  static String weekdayShortLabel(int isoWeekday) {
    // 2026-11-23 is a Monday (ISO weekday 1).
    final clamped = isoWeekday.clamp(1, 7);
    final ref = DateTime(2026, 11, 22 + clamped);
    return _weekdayShortFormat.format(ref);
  }

  /// Returns full weekday name (`Monday` .. `Sunday`).
  static String weekdayFullLabel(int isoWeekday) {
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return names[(isoWeekday.clamp(1, 7)) - 1];
  }

  /// Returns `Today`, `Yesterday`, or formatted date relative to [now].
  static String relativeDayLabel(DateTime dt, {DateTime? now}) {
    final reference = dateOnly(now ?? DateTime.now());
    final target = dateOnly(dt);
    final diff = daysBetween(target, reference);
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff == -1) return 'Tomorrow';
    return fullDateLabel(target);
  }

  /// Returns a warm greeting for the given 24-hour [hour].
  static String greetingForHour(int hour) {
    final normalized = hour.clamp(0, 23);
    if (normalized < 12) return 'Good morning';
    if (normalized < 17) return 'Good afternoon';
    return 'Good evening';
  }
}
