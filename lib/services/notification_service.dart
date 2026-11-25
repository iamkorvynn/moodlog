import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Contract for scheduling and managing daily MoodLog check-in reminders.
abstract class NotificationService {
  Future<void> init();
  Future<bool> requestPermissions();
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    String title = 'Daily MoodLog Check-In',
    String body = 'How are you feeling today? Take a moment to log your mood.',
  });
  Future<void> cancelDailyReminder();
  Future<void> showTestNotification({
    String title = 'MoodLog Reminder Test',
    String body = 'Daily reminders are ready to nudge you gently.',
  });
}

/// Computes the next local occurrence of [hour]:[minute] relative to [now].
DateTime computeNextReminderDateTime({
  required int hour,
  required int minute,
  DateTime? now,
}) {
  final reference = now ?? DateTime.now();
  var candidate = DateTime(
    reference.year,
    reference.month,
    reference.day,
    hour.clamp(0, 23),
    minute.clamp(0, 59),
  );
  if (!candidate.isAfter(reference)) {
    candidate = candidate.add(const Duration(days: 1));
  }
  return candidate;
}

/// Recording no-op notification implementation used in widget and unit tests.
class NoopNotificationService implements NotificationService {
  bool initialized = false;
  bool permissionGranted = true;
  int? scheduledHour;
  int? scheduledMinute;
  int scheduleCount = 0;
  int cancelCount = 0;
  int testNotificationCount = 0;

  @override
  Future<void> init() async {
    initialized = true;
  }

  @override
  Future<bool> requestPermissions() async => permissionGranted;

  @override
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    String title = 'Daily MoodLog Check-In',
    String body = 'How are you feeling today? Take a moment to log your mood.',
  }) async {
    scheduledHour = hour;
    scheduledMinute = minute;
    scheduleCount++;
  }

  @override
  Future<void> cancelDailyReminder() async {
    scheduledHour = null;
    scheduledMinute = null;
    cancelCount++;
  }

  @override
  Future<void> showTestNotification({
    String title = 'MoodLog Reminder Test',
    String body = 'Daily reminders are ready to nudge you gently.',
  }) async {
    testNotificationCount++;
  }
}

/// Platform-backed notification service wrapping `flutter_local_notifications`.
class LocalNotificationService implements NotificationService {
  LocalNotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int dailyReminderId = 601;
  static const int testNotificationId = 602;
  static const String channelId = 'moodlog_daily_reminder';
  static const String channelName = 'Daily Check-In Reminders';
  static const String channelDescription =
      'Gentle evening reminder to log your daily mood and journal note.';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  @override
  Future<void> init() async {
    if (_initialized) return;
    _configureLocalTimezone();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _plugin.initialize(initSettings);
    _initialized = true;
  }

  void _configureLocalTimezone() {
    tz_data.initializeTimeZones();
    final offsetMs = DateTime.now().timeZoneOffset.inMilliseconds;
    tz.Location? matched;
    for (final loc in tz.timeZoneDatabase.locations.values) {
      if (loc.currentTimeZone.offset == offsetMs) {
        matched = loc;
        break;
      }
    }
    tz.setLocalLocation(matched ?? tz.UTC);
  }

  NotificationDetails get _notificationDetails {
    const androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    const darwinDetails = DarwinNotificationDetails();
    return const NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );
  }

  @override
  Future<bool> requestPermissions() async {
    await init();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final granted = await androidImpl?.requestNotificationsPermission();
      return granted ?? true;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final iosImpl = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final granted = await iosImpl?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? true;
    }
    return true;
  }

  @override
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    String title = 'Daily MoodLog Check-In',
    String body = 'How are you feeling today? Take a moment to log your mood.',
  }) async {
    await init();
    await _plugin.cancel(dailyReminderId);

    final nextLocal = computeNextReminderDateTime(hour: hour, minute: minute);
    final scheduled = tz.TZDateTime(
      tz.local,
      nextLocal.year,
      nextLocal.month,
      nextLocal.day,
      nextLocal.hour,
      nextLocal.minute,
    );

    await _plugin.zonedSchedule(
      dailyReminderId,
      title,
      body,
      scheduled,
      _notificationDetails,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> cancelDailyReminder() async {
    await init();
    await _plugin.cancel(dailyReminderId);
  }

  @override
  Future<void> showTestNotification({
    String title = 'MoodLog Reminder Test',
    String body = 'Daily reminders are ready to nudge you gently.',
  }) async {
    await init();
    await _plugin.show(
      testNotificationId,
      title,
      body,
      _notificationDetails,
    );
  }
}
