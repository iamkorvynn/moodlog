import 'package:material_ui/material_ui.dart';

import 'mood_level.dart';

/// Preferred theme setting stored locally.
enum AppThemePreference {
  system('system', 'System'),
  light('light', 'Light'),
  dark('dark', 'Dark');

  const AppThemePreference(this.storageKey, this.label);

  final String storageKey;
  final String label;

  ThemeMode toThemeMode() {
    switch (this) {
      case AppThemePreference.system:
        return ThemeMode.system;
      case AppThemePreference.light:
        return ThemeMode.light;
      case AppThemePreference.dark:
        return ThemeMode.dark;
    }
  }

  static AppThemePreference fromStorage(String? value) {
    return values.firstWhere(
      (item) => item.storageKey == value,
      orElse: () => AppThemePreference.system,
    );
  }
}

/// User preferences for reminders, mood labels, and appearance.
class AppSettings {
  AppSettings({
    this.reminderEnabled = true,
    this.reminderHour = 21,
    this.reminderMinute = 0,
    Map<int, String>? moodLabels,
    this.themePreference = AppThemePreference.system,
  }) : moodLabels = Map<int, String>.unmodifiable({
         ...MoodLevel.defaultLabels,
         ...?moodLabels,
       });

  /// Whether daily check-in notifications are scheduled.
  final bool reminderEnabled;

  /// Hour of the day (0..23) for the daily reminder; default 21 (9:00 PM).
  final int reminderHour;

  /// Minute of the hour (0..59) for the daily reminder; default 0.
  final int reminderMinute;

  /// Custom labels per mood score (1..5).
  final Map<int, String> moodLabels;

  /// Theme preference (system, light, or dark).
  final AppThemePreference themePreference;

  /// Reminder time expressed as Material [TimeOfDay].
  TimeOfDay get reminderTime =>
      TimeOfDay(hour: reminderHour, minute: reminderMinute);

  /// True when reminder is enabled at the default 9:00 PM schedule.
  bool get isDefaultReminder =>
      reminderEnabled && reminderHour == 21 && reminderMinute == 0;

  /// Resolves the active label for [level].
  String labelFor(MoodLevel level) => level.labelWith(moodLabels);

  AppSettings copyWith({
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    Map<int, String>? moodLabels,
    AppThemePreference? themePreference,
  }) {
    return AppSettings(
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      moodLabels: moodLabels ?? this.moodLabels,
      themePreference: themePreference ?? this.themePreference,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'reminderEnabled': reminderEnabled,
      'reminderHour': reminderHour,
      'reminderMinute': reminderMinute,
      'moodLabels': {
        for (final entry in moodLabels.entries) entry.key.toString(): entry.value,
      },
      'themePreference': themePreference.storageKey,
    };
  }

  factory AppSettings.fromJson(Map<String, Object?> json) {
    final rawLabels = json['moodLabels'];
    final parsedLabels = <int, String>{};
    if (rawLabels is Map) {
      for (final entry in rawLabels.entries) {
        final key = int.tryParse(entry.key.toString());
        if (key != null && key >= 1 && key <= 5 && entry.value != null) {
          final val = entry.value.toString().trim();
          if (val.isNotEmpty) {
            parsedLabels[key] = val;
          }
        }
      }
    }

    return AppSettings(
      reminderEnabled: json['reminderEnabled'] as bool? ?? true,
      reminderHour: ((json['reminderHour'] as num?)?.toInt() ?? 21).clamp(0, 23),
      reminderMinute: ((json['reminderMinute'] as num?)?.toInt() ?? 0).clamp(
        0,
        59,
      ),
      moodLabels: parsedLabels,
      themePreference: AppThemePreference.fromStorage(
        json['themePreference'] as String?,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AppSettings) return false;
    if (reminderEnabled != other.reminderEnabled ||
        reminderHour != other.reminderHour ||
        reminderMinute != other.reminderMinute ||
        themePreference != other.themePreference ||
        moodLabels.length != other.moodLabels.length) {
      return false;
    }
    for (final key in moodLabels.keys) {
      if (moodLabels[key] != other.moodLabels[key]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    reminderEnabled,
    reminderHour,
    reminderMinute,
    themePreference,
    Object.hashAll(moodLabels.entries.map((e) => Object.hash(e.key, e.value))),
  );

  @override
  String toString() =>
      'AppSettings(reminder: $reminderEnabled @$reminderHour:$reminderMinute, theme: ${themePreference.storageKey})';
}
