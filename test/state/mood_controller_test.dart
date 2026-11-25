import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_level.dart';
import 'package:moodlog/services/in_memory_mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

void main() {
  late InMemoryMoodRepository repo;
  late NoopNotificationService notifications;
  late DateTime currentClock;
  late MoodController controller;

  setUp(() async {
    currentClock = DateTime(2026, 11, 25, 20, 0);
    repo = InMemoryMoodRepository();
    notifications = NoopNotificationService();
    controller = MoodController(
      repository: repo,
      notificationService: notifications,
      clock: () => currentClock,
    );
    await controller.load();
  });

  group('MoodController', () {
    test('initializes empty with zero entries and 6 default tags', () {
      expect(controller.isInitialized, isTrue);
      expect(controller.isLoading, isFalse);
      expect(controller.entries, isEmpty);
      expect(controller.todayEntry, isNull);
      expect(controller.tags.length, 6);
      expect(controller.streakInfo.currentStreak, 0);
      expect(controller.trendStats.average7Days, isNull);
    });

    test('saveCheckIn logs today entry and updates existing day in place', () async {
      await controller.saveCheckIn(
        date: currentClock,
        mood: 4,
        note: 'Productive morning',
        tags: ['Work', 'Sleep', 'Work'],
      );
      expect(controller.entries.length, 1);
      expect(controller.todayEntry?.mood, 4);
      expect(controller.todayEntry?.tags, ['Work', 'Sleep']);
      expect(controller.streakInfo.checkedInToday, isTrue);
      expect(controller.streakInfo.currentStreak, 1);

      await controller.saveCheckIn(
        date: currentClock,
        mood: 5,
        note: 'Even better evening!',
        tags: ['Exercise'],
      );
      expect(controller.entries.length, 1);
      expect(controller.todayEntry?.mood, 5);
      expect(controller.todayEntry?.note, 'Even better evening!');
    });

    test('deleteEntry removes entry and updates streak analytics', () async {
      await controller.saveCheckIn(date: currentClock, mood: 4);
      expect(controller.entries.length, 1);

      await controller.deleteEntry('2026-11-25');
      expect(controller.entries, isEmpty);
      expect(controller.todayEntry, isNull);
      expect(controller.streakInfo.currentStreak, 0);
    });

    test('addCustomTag and deleteCustomTag manage custom tags', () async {
      await controller.addCustomTag('Reading');
      expect(controller.tags.any((t) => t.name == 'Reading'), isTrue);

      await controller.deleteCustomTag('Reading');
      expect(controller.tags.any((t) => t.name == 'Reading'), isFalse);
    });

    test('updateReminder schedules or cancels notifications and persists settings', () async {
      final ok = await controller.updateReminder(
        enabled: true,
        hour: 21,
        minute: 30,
      );
      expect(ok, isTrue);
      expect(notifications.scheduledHour, 21);
      expect(notifications.scheduledMinute, 30);
      expect(controller.settings.reminderHour, 21);
      expect(controller.settings.reminderMinute, 30);

      await controller.updateReminder(enabled: false, hour: 21, minute: 30);
      expect(controller.settings.reminderEnabled, isFalse);
      expect(notifications.cancelCount, 1);
    });

    test('updateReminder disables toggle when permission denied', () async {
      notifications.permissionGranted = false;
      final ok = await controller.updateReminder(
        enabled: true,
        hour: 20,
        minute: 0,
      );
      expect(ok, isFalse);
      expect(controller.settings.reminderEnabled, isFalse);
    });

    test('updateMoodLabel and resetMoodLabels persist custom labels', () async {
      await controller.updateMoodLabel(5, 'Thriving');
      expect(controller.settings.labelFor(MoodLevel.great), 'Thriving');

      await controller.resetMoodLabels();
      expect(controller.settings.labelFor(MoodLevel.great), 'Great');
    });

    test('updateThemePreference updates theme setting', () async {
      await controller.updateThemePreference(AppThemePreference.dark);
      expect(controller.settings.themePreference, AppThemePreference.dark);
    });

    test('exportJson produces valid JSON with current entries', () async {
      await controller.saveCheckIn(
        date: currentClock,
        mood: 4,
        note: 'Walked outside',
        tags: ['Health'],
      );
      final jsonStr = controller.exportJson();
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      expect(decoded['entryCount'], 1);
      expect((decoded['entries'] as List).first['note'], 'Walked outside');
    });

    test('clearAllData wipes entries, custom tags, and resets reminder', () async {
      await controller.saveCheckIn(date: currentClock, mood: 5);
      await controller.addCustomTag('Art');
      await controller.updateMoodLabel(5, 'Bliss');

      await controller.clearAllData();
      expect(controller.entries, isEmpty);
      expect(controller.tags.length, 6);
      expect(controller.settings.labelFor(MoodLevel.great), 'Great');
      expect(notifications.cancelCount, greaterThanOrEqualTo(1));
    });
  });
}
